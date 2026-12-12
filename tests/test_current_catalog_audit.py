import importlib.util
from pathlib import Path
import unittest

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('current_catalog_audit', ROOT/'analysis/scripts/audit_current_catalog.py')
module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)

class AuditRulesTests(unittest.TestCase):
    def test_provider_missing_and_empty_are_unknown_not_positive(self):
        self.assertFalse(module.has_provider({},'CN'))
        self.assertFalse(module.has_provider({'CN':[]},'CN'))
        self.assertTrue(module.has_provider({'CN':['Example']},'CN'))

    def test_unrated_zero_is_not_a_zero_quality_rating(self):
        self.assertFalse(module.rated(0,0))
        self.assertFalse(module.rated(10,0))
        self.assertTrue(module.rated(0,3))
        self.assertFalse(module.rated(float('nan'),10))

    def test_merge_preserves_historical_providers_without_changing_inputs(self):
        old={'id':1,'title':'Old','region_providers':{'HK':{'link':'https://example.org/watch','flatrate':[{'provider_name':'Example'}]}}}
        new={'id':1,'title':'New','region_providers':{}}
        _,bundled=module.reconstruct([old],[new])
        self.assertEqual(bundled[1]['title'],'New')
        self.assertEqual(bundled[1]['providers'],{'HK':['Example']})
        self.assertEqual(new['region_providers'],{})

    def test_interquartile_definition_matches_inclusive_quantiles(self):
        result=module.summarize([1,2,3,4])
        self.assertEqual(result['median'],2.5)
        self.assertEqual(result['q1'],1.75)
        self.assertEqual(result['q3'],3.25)
        self.assertEqual(module.summarize([]),{'n':0})
