import 'dart:convert';

final Map<String, dynamic> catalogFeedJson = {
  'version': 1,
  'items': [
    {
      'name': 'VLC_Media_Player',
      'description': '<p>A free and open source <b>cross-platform</b> multimedia player.</p>',
      'categories': ['AudioVideo', 'Video'],
      'authors': [
        {'name': 'VideoLAN', 'url': 'https://github.com/videolan'},
      ],
      'license': 'GPL-2.0',
      'links': [
        {'type': 'GitHub', 'url': 'videolan/vlc'},
        {'type': 'Download', 'url': 'https://github.com/videolan/vlc/releases'},
      ],
      'icons': ['VLC/icons/128x128/vlc.png'],
      'screenshots': ['VLC/screenshot.png'],
    },
    {
      'name': 'VS-Code',
      'description': 'Code editing redefined.',
      'categories': ['Development'],
      'authors': [
        {'name': 'Microsoft', 'url': 'https://github.com/microsoft'},
      ],
      'license': 'MIT',
      'links': [
        {'type': 'GitHub', 'url': 'microsoft/vscode'},
        {
          'type': 'Download',
          'url': 'https://github.com/microsoft/vscode/releases',
        },
      ],
      'icons': ['https://example.com/vscode.png'],
      'screenshots': [],
    },
    {
      'name': 'Audacity',
      'description': 'Multi-track audio editor and recorder.',
      'categories': ['Audio'],
      'authors': [
        {'name': 'Audacity Team', 'url': 'https://github.com/audacity'},
      ],
      'license': 'GPL-3.0',
      'links': [
        {'type': 'GitHub', 'url': 'audacity/audacity'},
        {
          'type': 'Download',
          'url': 'https://github.com/audacity/audacity/releases',
        },
      ],
      'icons': null,
      'screenshots': null,
    },
    {
      'name': 'Krita',
      'description': 'Digital painting application.',
      'categories': ['Graphics'],
      'authors': [
        {'name': 'KDE', 'url': 'https://github.com/KDE'},
      ],
      'license': 'GPL-3.0',
      'links': [
        {'type': 'Download', 'url': 'https://krita.org/download/'},
      ],
      'icons': ['Krita/icons/krita.png'],
      'screenshots': ['Krita/screenshot.png'],
    },
    {
      'name': 'Mystery_Tool',
      'description': null,
      'categories': null,
      'authors': null,
      'license': null,
      'links': null,
      'icons': [],
      'screenshots': null,
    },
  ],
};

final String featuredAppsJson = jsonEncode({
  'VLC': catalogFeedJson['items'][0],
  'Krita': catalogFeedJson['items'][3],
});

final List<Map<String, dynamic>> vlcReleasesJson = [
  {
    'name': 'v3.0.21',
    'tag_name': '3.0.21',
    'created_at': '2025-06-15T10:30:00Z',
    'assets': [
      {
        'name': 'VLC-3.0.21-x86_64.AppImage',
        'size': 45000000,
        'browser_download_url': 'https://github.com/videolan/vlc/releases/download/3.0.21/VLC-3.0.21-x86_64.AppImage',
      },
      {
        'name': 'VLC-3.0.21-arm64.AppImage',
        'size': 42000000,
        'browser_download_url': 'https://github.com/videolan/vlc/releases/download/3.0.21/VLC-3.0.21-arm64.AppImage',
      },
      {
        'name': 'VLC-3.0.21-source.tar.gz',
        'size': 12000000,
        'browser_download_url': 'https://github.com/videolan/vlc/releases/download/3.0.21/VLC-3.0.21-source.tar.gz',
      },
    ],
  },
  {
    'name': 'v3.0.20',
    'tag_name': '3.0.20',
    'created_at': '2025-01-10T08:00:00Z',
    'assets': [
      {
        'name': 'VLC-3.0.20-source.tar.gz',
        'size': 11000000,
        'browser_download_url': 'https://github.com/videolan/vlc/releases/download/3.0.20/VLC-3.0.20-source.tar.gz',
      },
    ],
  },
];
