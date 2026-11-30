import unittest

from build import LANGUAGES
from latency import MODELS, schedule
from latency_report import RUNNERS, verify_hosts


class MatchedLatencyTests(unittest.TestCase):
    def hosts(self):
        reports = []
        for runner, platform in RUNNERS.items():
            arm = runner.endswith("-arm")
            info = {"admitted": True, "allocation": runner, "cpu_model": "Microsoft Azure Cobalt 100" if arm else "AMD EPYC 9V74",
                    "azure_vm_size": "Standard_D2pds_v6" if arm else "Standard_D2ads_v6", "logical_cpus": 2}
            for model in MODELS:
                reports.append(dict(platform=platform, runner=runner, host=info.copy(), model=model, clients={lang: {"lengths":{"100": {}, "500": {}}} for lang in LANGUAGES}))
        return reports

    def test_each_language_receives_the_same_lengths_and_warmups(self):
        calls = schedule(20)
        self.assertEqual(calls, schedule(20))
        for length in (100, 500):
            self.assertEqual(sum(len(text) == length and warm for warm, text in calls), 2)
            self.assertEqual(sum(len(text) == length and not warm for warm, text in calls), 20)

    def test_exact_cpu_and_size_required_across_operating_systems(self):
        reports = self.hosts()
        self.assertEqual(len(verify_hosts(reports)), 12)
        for field, wrong in [("cpu_model", "Neoverse-N2"), ("azure_vm_size", "Standard_D2ps_v6"), ("logical_cpus", 4)]:
            with self.subTest(field=field):
                records = self.hosts()
                for record in records:
                    if record["runner"] == "ubuntu-24.04-arm":
                        record["host"][field] = wrong
                with self.assertRaises(ValueError):
                    verify_hosts(records)

    def test_models_must_share_one_allocation_per_platform(self):
        reports = self.hosts()
        reports[1]["host"]["allocation"] = "second-allocation"
        with self.assertRaises(ValueError):
            verify_hosts(reports)
