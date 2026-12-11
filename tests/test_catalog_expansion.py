import importlib.util
import unittest
from pathlib import Path

path = Path(__file__).resolve().parents[1] / 'data-scripts/expand_catalog_v2.py'
spec = importlib.util.spec_from_file_location('expansion', path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class CatalogTests(unittest.TestCase):
    def test_deduplicate_by_id_keep_chinese_localization(self):
        rows = [{'id': 1, 'title': '中文名'}, {'id': 1, 'title': '重复'}, {'id': 2, 'title': '另一部'}]
        self.assertEqual([r['title'] for r in module.unique_movies(rows)], ['中文名', '另一部'])

    def test_does_not_drop_movies_without_provider_coverage(self):
        self.assertEqual(len(module.unique_movies([{'id': 1, 'title': '电影', 'region_providers': {}}])), 1)

    def test_invalid_ids_and_adult_titles_excluded(self):
        rows = [{'id': 0}, {'id': '1'}, {'id': 2, 'adult': True}, {'id': 3}]
        self.assertEqual([r['id'] for r in module.unique_movies(rows)], [3])

if __name__ == '__main__':
    unittest.main()
