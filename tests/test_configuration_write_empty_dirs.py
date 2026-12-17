import configparser
import os
import tempfile
import unittest
from unittest.mock import patch

import main


class ConfigurationWriteEmptyDirsTest(unittest.TestCase):
    def test_write_uses_fallback_when_directory_list_is_empty(self):
        with tempfile.TemporaryDirectory() as directory:
            target = os.path.join(directory, 'config')
            config = main.Configuration()
            config.user = 'test'
            config.plugin_dir = ''
            config.emoji_support = False
            with patch.object(main.Configuration, '_dirs', []), patch('main.os.path.dirname', return_value=directory):
                with patch('main.os.makedirs'):
                    with patch('builtins.open', unittest.mock.mock_open()) as open_file:
                        config.write()
            open_file.assert_called_once_with('.sts', 'w')


if __name__ == '__main__':
    unittest.main()
