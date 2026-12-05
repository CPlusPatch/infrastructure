# Scrapers and vulnerability scanners that banlist.nix keeps out. Addresses are tagged with
# their origin AS, owner, country and network type
{
  # Shell globs, matched from the start of the path
  paths = [
    "/.env*"
    "/.git*"
    "/wp-login.php*"
    "/wp-admin.php*"
    "/wp-good.php*"
    "/wp-login*"
    "/wp-admin*"
    "/wp-content*"
    "/wp-plain*"
    "/wordpress*"
    "/xmlrpc.php*"
    "/wp-json*"
    "/ueditor*"
    "/php-cgi*"
    "/user.php*"
    "/.vscode*"
    "/admin.php*"
    "/adminfuns.php*"
    "/.aws/*"
    "/aws/*"
    "/aws.yml"
    "/*CKeditor*"
    "/wp-includes*"
    "/.circleci*"
    "/ecmseditor*"
    "*/DownSys/*"
    "*/phpformbuilder/*"
    "*/tinymce/*"
  ];

  userAgents = "(?i)(AI2Bot|OAI-SearchBot|ChatGPT|GPTBot|openai|allenai|Bytespider|bytedance|Meta-External|Applebot|CCBot|Diffbot|Amazon|Google-Extended|Facebook|Twitter|anthropic-ai|Claude|cohere-|FriendlyCrawler|DuckAssistBot|Crawlspace|iaskspider|ICC-Crawler|PetalBot|Scrapy|Semrush|Sidetrade|Webzio|Google-CloudVertexBot|peer39_|dataforseo|omgili|GoogleAgent|NovaAct|devin|bigsur|gemini-deep|LinerBot|Mistral|Perplexity|cotoyogi|datenbank|netestate|PanguBot|AddSearchBot|YouBot|cludo|seranking|Censys|ahrefs|babbar|alibaba|Not_A|zhanzhang|scrapy|tiktok|dotbot|lyrenth|CragCrawler|Andibot|opencode|Scrapy|YandexAdditionalBot|LinkupBot|LinerBot|img2dataset|Gemini-Deep-Research|FriendlyCrawler|EchoboxBot|DeepSeekBot|AzureAI|AgentTimes|YepBot|Baiduspider|ElevenlabsCrawler|Reflectionbot|KeenableBot|MJ12bot|WeathervaneIntelResearchBot|domaincrawler|WardyneBot)";

  headers = {
    include = [
      {
        name = "Cf-Worker";
        value = "*";
      }
    ];
    exclude = [
      {
        name = "Cf-Worker";
        value = "discordapp.net";
      }
    ];
  };

  # Only dropped when their user agent is also Google's
  googlebot = {
    userAgents = "(?i)(googlebot|GoogleOther)";
    ips = [
      "34.22.85.0/27" # AS396982, Google LLC, US, cloud
      "34.64.82.64/28" # AS396982, Google LLC, US, cloud
      "34.65.242.112/28" # AS396982, Google LLC, US, cloud
      "34.80.50.80/28" # AS396982, Google LLC, US, cloud
      "34.88.194.0/28" # AS396982, Google LLC, US, cloud
      "34.89.10.80/28" # AS396982, Google LLC, US, cloud
      "34.89.198.80/28" # AS396982, Google LLC, US, cloud
      "34.96.162.48/28" # AS396982, Google LLC, US, cloud
      "34.100.182.96/28" # AS396982, Google LLC, US, cloud
      "34.101.50.144/28" # AS396982, Google LLC, US, cloud
      "34.118.66.0/28" # AS396982, Google LLC, US, cloud
      "34.118.254.0/28" # AS396982, Google LLC, US, cloud
      "34.126.178.96/28" # AS396982, Google LLC, US, cloud
      "34.146.150.144/28" # AS396982, Google LLC, US, cloud
      "34.147.110.144/28" # AS396982, Google LLC, US, cloud
      "34.151.74.144/28" # AS396982, Google LLC, US, cloud
      "34.152.50.64/28" # AS396982, Google LLC, US, cloud
      "34.154.114.144/28" # AS396982, Google LLC, US, cloud
      "34.155.98.32/28" # AS396982, Google LLC, US, cloud
      "34.165.18.176/28" # AS396982, Google LLC, US, cloud
      "34.175.160.64/28" # AS396982, Google LLC, US, cloud
      "34.176.130.16/28" # AS396982, Google LLC, US, cloud
      "34.193.163.52/32" # AS14618, Amazon.com, Inc, US, cloud
      "35.247.243.240/28" # AS396982, Google LLC, US, cloud
      "66.220.144.0/20" # AS32934, Facebook, Inc, US, company
      "66.249.64.0/19" # AS15169, Google LLC, US, cloud
      "192.178.4.0/25" # AS15169, Google LLC, US, cloud
      "192.178.4.128/26" # AS15169, Google LLC, US, cloud
      "192.178.4.192/27" # AS15169, Google LLC, US, cloud
      "192.178.5.0/27" # AS15169, Google LLC, US, cloud
      "192.178.6.0/23" # AS15169, Google LLC, US, cloud
      "2001:41d0:203:765::/128" # AS16276, OVH SAS, FR, hosting
      "2001:4860:4801:2::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:c::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:f::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:10::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:12::/63" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:14::/62" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:18::/61" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:20::/59" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:40::/63" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:42::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:44::/62" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:48::/62" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:4c::/63" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:4e::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:50::/61" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:58::/63" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:60::/60" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:70::/61" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:78::/62" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:7c::/63" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:80::/61" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:88::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:90::/61" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:a0::/61" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:a8::/62" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:ac::/63" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:ae::/64" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:b0::/62" # AS15169, Google LLC, US, cloud
      "2001:4860:4801:b4::/63" # AS15169, Google LLC, US, cloud
    ];
  };

  ips = [
    "1.94.196.109/32" # AS55990, Huawei Cloud Service data center, CN, cloud
    "1.178.32.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2.27.161.0/24" # AS21859, Zenlayer Inc, US, hosting
    "3.128.0.0/9" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "4.151.71.176/28" # AS8075, Microsoft Corporation, US, cloud
    "4.151.119.48/28" # AS8075, Microsoft Corporation, US, cloud
    "4.151.241.240/28" # AS8075, Microsoft Corporation, US, cloud
    "4.151.244.224/28" # AS8075, Microsoft Corporation, US, cloud
    "4.151.245.0/28" # AS8075, Microsoft Corporation, US, cloud
    "4.189.118.208/28" # AS8075, Microsoft Corporation, US, cloud
    "4.189.119.48/28" # AS8075, Microsoft Corporation, US, cloud
    "4.196.118.112/28" # AS8075, Microsoft Corporation, US, cloud
    "4.196.198.80/28" # AS8075, Microsoft Corporation, US, cloud
    "4.197.19.176/28" # AS8075, Microsoft Corporation, US, cloud
    "4.197.22.112/28" # AS8075, Microsoft Corporation, US, cloud
    "4.197.22.160/28" # AS8075, Microsoft Corporation, US, cloud
    "4.197.23.176/28" # AS8075, Microsoft Corporation, US, cloud
    "4.197.64.0/27" # AS8075, Microsoft Corporation, US, cloud
    "4.197.64.48/28" # AS8075, Microsoft Corporation, US, cloud
    "4.197.64.64/28" # AS8075, Microsoft Corporation, US, cloud
    "4.197.115.112/28" # AS8075, Microsoft Corporation, US, cloud
    "4.205.128.176/28" # AS8075, Microsoft Corporation, US, cloud
    "4.224.0.0/12" # AS8075, Microsoft Corporation, US, cloud
    "5.101.96.0/21" # AS14061, DigitalOcean, LLC, US, hosting
    "5.181.224.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "5.252.82.0/24" # AS21859, Zenlayer Inc, US, hosting
    "8.23.192.0/23" # AS21859, Zenlayer Inc, US, hosting
    "8.25.194.0/23" # AS35995, Twitter Inc, US, company
    "8.25.196.0/23" # AS35995, Twitter Inc, US, company
    "8.208.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "8.209.0.0/19" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "8.209.36.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "8.209.40.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "8.209.48.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "8.209.64.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "8.209.128.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "8.210.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "8.212.0.0/14" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "8.216.0.0/13" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "13.65.138.96/27" # AS8075, Microsoft Corporation, US, cloud
    "13.65.240.240/28" # AS8075, Microsoft Corporation, US, cloud
    "13.66.11.96/28" # AS8075, Microsoft Corporation, US, cloud
    "13.66.240.0/20" # AS8075, Microsoft Corporation, US, cloud
    "13.67.46.240/28" # AS8075, Microsoft Corporation, US, cloud
    "13.67.72.16/28" # AS8075, Microsoft Corporation, US, cloud
    "13.70.107.160/28" # AS8075, Microsoft Corporation, US, cloud
    "13.71.2.208/28" # AS8075, Microsoft Corporation, US, cloud
    "13.76.32.208/28" # AS8075, Microsoft Corporation, US, cloud
    "13.76.115.224/27" # AS8075, Microsoft Corporation, US, cloud
    "13.76.116.80/28" # AS8075, Microsoft Corporation, US, cloud
    "13.76.223.48/28" # AS8075, Microsoft Corporation, US, cloud
    "13.79.43.0/28" # AS8075, Microsoft Corporation, US, cloud
    "13.83.167.48/28" # AS8075, Microsoft Corporation, US, cloud
    "13.83.167.128/28" # AS8075, Microsoft Corporation, US, cloud
    "13.83.237.176/28" # AS8075, Microsoft Corporation, US, cloud
    "13.200.0.0/13" # AS16509, Amazon.com, Inc, US, cloud
    "13.208.0.0/12" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "13.224.0.0/12" # AS16509, Amazon.com, Inc, US, cloud
    "14.1.112.0/22" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "14.102.227.0/24" # AS21859, Zenlayer Inc, US, hosting
    "14.137.132.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.136.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.152.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.155.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.156.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.161.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.163.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.164.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.170.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.169.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.179.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "14.137.172.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "17.0.0.0/8" # AS714, Apple Inc, US, company (and 2 more)
    "14.137.180.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "18.97.9.96/29" # AS14618, Amazon.com, Inc, US, cloud
    "18.97.1.228/30" # AS14618, Amazon.com, Inc, US, cloud
    "18.97.43.80/29" # AS14618, Amazon.com, Inc, US, cloud
    "18.97.21.0/30" # AS14618, Amazon.com, Inc, US, cloud
    "20.0.53.96/28" # AS8075, Microsoft Corporation, US, cloud
    "18.210.92.235/32" # AS14618, Amazon.com, Inc, US, cloud
    "20.25.151.224/28" # AS8075, Microsoft Corporation, US, cloud
    "20.14.99.96/28" # AS8075, Microsoft Corporation, US, cloud
    "20.42.10.176/28" # AS8075, Microsoft Corporation, US, cloud
    "20.27.94.128/28" # AS8075, Microsoft Corporation, US, cloud
    "20.48.0.0/12" # AS8075, Microsoft Corporation, US, cloud
    "20.45.178.144/28" # AS8075, Microsoft Corporation, US, cloud
    "20.63.221.64/28" # AS8075, Microsoft Corporation, US, cloud
    "20.55.229.144/28" # AS8075, Microsoft Corporation, US, cloud
    "20.90.7.144/28" # AS8075, Microsoft Corporation, US, cloud
    "20.66.31.160/28" # AS8075, Microsoft Corporation, US, cloud
    "20.97.189.96/28" # AS8075, Microsoft Corporation, US, cloud
    "20.97.188.144/28" # AS8075, Microsoft Corporation, US, cloud
    "20.102.212.144/28" # AS8075, Microsoft Corporation, US, cloud
    "20.98.13.96/28" # AS8075, Microsoft Corporation, US, cloud
    "20.125.66.80/28" # AS8075, Microsoft Corporation, US, cloud
    "20.117.22.224/28" # AS8075, Microsoft Corporation, US, cloud
    "20.125.144.144/28" # AS8075, Microsoft Corporation, US, cloud
    "20.125.112.224/28" # AS8075, Microsoft Corporation, US, cloud
    "20.193.50.32/28" # AS8075, Microsoft Corporation, US, cloud
    "20.160.0.0/12" # AS8075, Microsoft Corporation, US, cloud
    "20.194.1.0/28" # AS8075, Microsoft Corporation, US, cloud
    "20.194.0.208/28" # AS8075, Microsoft Corporation, US, cloud
    "20.198.67.96/28" # AS8075, Microsoft Corporation, US, cloud
    "20.194.157.176/28" # AS8075, Microsoft Corporation, US, cloud
    "20.210.154.128/28" # AS8075, Microsoft Corporation, US, cloud
    "20.204.24.240/28" # AS8075, Microsoft Corporation, US, cloud
    "20.210.211.192/28" # AS8075, Microsoft Corporation, US, cloud
    "20.210.174.208/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.188.192/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.187.208/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.219.128/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.214.16/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.219.208/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.219.160/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.220.128/26" # AS8075, Microsoft Corporation, US, cloud
    "20.215.220.64/26" # AS8075, Microsoft Corporation, US, cloud
    "20.227.140.32/28" # AS8075, Microsoft Corporation, US, cloud
    "20.215.220.192/27" # AS8075, Microsoft Corporation, US, cloud
    "20.235.75.208/28" # AS8075, Microsoft Corporation, US, cloud
    "20.228.106.176/28" # AS8075, Microsoft Corporation, US, cloud
    "20.246.77.240/28" # AS8075, Microsoft Corporation, US, cloud
    "20.235.87.224/28" # AS8075, Microsoft Corporation, US, cloud
    "23.27.112.0/24" # AS21859, Zenlayer Inc, US, hosting
    "20.249.63.208/28" # AS8075, Microsoft Corporation, US, cloud
    "23.91.102.0/23" # AS21859, Zenlayer Inc, US, hosting
    "23.90.128.0/18" # AS21859, Zenlayer Inc, US, hosting
    "23.97.109.224/28" # AS8075, Microsoft Corporation, US, cloud
    "23.91.108.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.98.178.64/28" # AS8075, Microsoft Corporation, US, cloud
    "23.98.142.176/28" # AS8075, Microsoft Corporation, US, cloud
    "23.98.186.64/28" # AS8075, Microsoft Corporation, US, cloud
    "23.98.179.16/28" # AS8075, Microsoft Corporation, US, cloud
    "23.98.186.160/27" # AS8075, Microsoft Corporation, US, cloud
    "23.98.186.96/28" # AS8075, Microsoft Corporation, US, cloud
    "23.98.186.224/28" # AS8075, Microsoft Corporation, US, cloud
    "23.98.186.192/28" # AS8075, Microsoft Corporation, US, cloud
    "23.102.140.144/28" # AS8075, Microsoft Corporation, US, cloud
    "23.102.140.112/28" # AS8075, Microsoft Corporation, US, cloud
    "23.139.252.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.102.141.32/28" # AS8075, Microsoft Corporation, US, cloud
    "23.154.44.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.154.4.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.154.84.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.154.76.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.154.108.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.154.92.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.154.148.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.154.140.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.236.70.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.236.65.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.236.104.0/22" # AS21859, Zenlayer Inc, US, hosting
    "23.236.96.0/21" # AS21859, Zenlayer Inc, US, hosting
    "23.236.110.0/24" # AS21859, Zenlayer Inc, US, hosting
    "23.236.108.0/23" # AS21859, Zenlayer Inc, US, hosting
    "23.248.160.0/19" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "23.236.112.0/20" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "27.106.0.0/17" # AS136907, HUAWEI CLOUDS, HK, cloud
    "23.251.96.0/19" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "31.13.24.0/21" # AS32934, Facebook, Inc, US, company
    "27.255.0.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "31.22.107.0/24" # AS9304, HGC Global Communications Limited, HK, isp
    "31.13.64.0/18" # AS32934, Facebook, Inc, US, company
    "31.57.35.0/24" # AS21859, Zenlayer Inc, US, hosting
    "31.40.204.0/24" # AS44382, WhiteLabel Fiba Cloud Operation Company, LLC, US, hosting
    "31.57.228.0/24" # AS21859, Zenlayer Inc, US, hosting
    "31.57.100.0/24" # AS21859, Zenlayer Inc, US, hosting
    "31.216.56.0/24" # AS21859, Zenlayer Inc, US, hosting
    "31.99.202.0/24" # AS21859, Zenlayer Inc, US, hosting
    "36.255.194.0/24" # AS21859, Zenlayer Inc, US, hosting
    "36.255.193.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.28.244.0/22" # AS21859, Zenlayer Inc, US, hosting
    "37.202.222.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.38.252.0/22" # AS21859, Zenlayer Inc, US, hosting
    "38.33.144.0/20" # AS21859, Zenlayer Inc, US, hosting
    "38.81.105.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.46.79.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.109.249.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.86.195.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.128.10.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.128.8.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.131.128.0/22" # AS21859, Zenlayer Inc, US, hosting
    "38.130.118.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.135.99.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.131.237.0/24" # AS21859, Zenlayer Inc, US, hosting
    "38.183.160.0/20" # AS21859, Zenlayer Inc, US, hosting
    "38.143.41.0/24" # AS174, Cogent Communications, LLC, US, transit
    "40.27.35.0/24" # AS21859, Zenlayer Inc, US, hosting
    "39.183.128.0/19" # AS56041, China Mobile communications corporation, CN, mobile
    "40.67.183.160/27" # AS8075, Microsoft Corporation, US, cloud
    "40.67.175.0/25" # AS8075, Microsoft Corporation, US, cloud
    "40.77.167.0/24" # AS8075, Microsoft Corporation, US, cloud
    "40.75.14.224/28" # AS8075, Microsoft Corporation, US, cloud
    "40.81.234.144/28" # AS8075, Microsoft Corporation, US, cloud
    "40.81.134.128/27" # AS8075, Microsoft Corporation, US, cloud
    "40.84.180.224/28" # AS8075, Microsoft Corporation, US, cloud
    "40.84.180.64/28" # AS8075, Microsoft Corporation, US, cloud
    "40.84.220.192/28" # AS8075, Microsoft Corporation, US, cloud
    "40.84.181.32/28" # AS8075, Microsoft Corporation, US, cloud
    "40.84.221.224/28" # AS8075, Microsoft Corporation, US, cloud
    "40.84.221.208/28" # AS8075, Microsoft Corporation, US, cloud
    "42.115.136.126/32" # AS18403, FPT Telecom Company, VN, isp
    "40.90.214.16/28" # AS8075, Microsoft Corporation, US, cloud
    "40.183.227.0/24" # AS21859, Zenlayer Inc, US, hosting
    "40.116.73.208/28" # AS8075, Microsoft Corporation, US, cloud
    "42.201.128.0/17" # AS136907, HUAWEI CLOUDS, HK, cloud
    "42.112.139.148/32" # AS18403, FPT Telecom Company, VN, isp
    "43.92.0.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.90.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.4.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.3.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.8.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.7.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.20.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.10.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.24.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.23.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.44.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.32.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.59.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.48.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.62.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.60.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.72.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.64.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.80.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.78.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.88.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.85.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.100.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.90.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.104.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.103.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.109.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.107.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.112.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.110.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.118.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.116.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.122.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.120.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.98.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.96.124.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.102.0.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.100.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.103.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.102.192.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.108.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.104.0.0/14" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.112.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.110.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.116.0.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.114.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.117.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.116.192.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.118.128.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.118.0.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.120.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.119.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.123.0.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.122.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.124.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.123.128.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.174.120.0/23" # AS21859, Zenlayer Inc, US, hosting
    "43.126.0.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "43.229.152.0/24" # AS21859, Zenlayer Inc, US, hosting
    "43.225.140.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "43.243.195.0/24" # AS21859, Zenlayer Inc, US, hosting
    "43.242.137.0/24" # AS21859, Zenlayer Inc, US, hosting
    "43.255.104.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "43.249.8.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "45.10.69.0/24" # AS21859, Zenlayer Inc, US, hosting
    "44.192.0.0/10" # AS14618, Amazon.com, Inc, US, cloud (and 1 more)
    "45.40.48.0/21" # AS21859, Zenlayer Inc, US, hosting
    "45.10.70.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.40.58.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.40.60.0/22" # AS21859, Zenlayer Inc, US, hosting
    "45.43.32.0/22" # AS21859, Zenlayer Inc, US, hosting
    "45.43.38.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.43.40.0/21" # AS21859, Zenlayer Inc, US, hosting
    "45.43.48.0/22" # AS21859, Zenlayer Inc, US, hosting
    "45.43.128.0/18" # AS202496, prienai-sciences-Internet trafficforce, UAB, LT, unknown (and 22 more)
    "45.64.40.0/22" # AS32934, Facebook, Inc, US, company
    "45.81.129.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.81.130.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.119.5.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.124.252.0/22" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "45.128.144.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.131.176.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.132.236.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.133.176.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.133.236.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.134.80.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.137.8.0/23" # AS21859, Zenlayer Inc, US, hosting
    "45.141.148.148/32" # AS44382, WhiteLabel Fiba Cloud Operation Company, LLC, US, hosting
    "45.151.141.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.155.158.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.156.131.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.194.104.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "45.194.112.0/23" # AS11404, Wave Broadband, US, isp
    "45.199.186.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.202.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "45.203.40.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "45.207.168.0/24" # AS21859, Zenlayer Inc, US, hosting
    "45.226.116.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "45.232.132.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "45.251.136.0/22" # AS21859, Zenlayer Inc, US, hosting
    "45.252.8.0/24" # AS21859, Zenlayer Inc, US, hosting
    "46.102.232.0/24" # AS21859, Zenlayer Inc, US, hosting
    "46.203.46.0/24" # AS21859, Zenlayer Inc, US, hosting
    "46.224.73.201/32" # AS24940, Hetzner Online GmbH, DE, hosting
    "46.250.160.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "47.52.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.56.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.74.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.76.0.0/14" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.80.0.0/13" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.88.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.0.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.72.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.80.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.84.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.88.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.89.96.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.122.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.124.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.89.128.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.90.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.128.0.0/14" # AS16509, Amazon.com, Inc, US, cloud
    "47.235.0.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.235.8.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.235.12.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.235.16.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.236.0.0/14" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.240.0.0/14" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.244.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.246.32.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.66.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.68.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.72.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.82.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.84.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.88.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.246.92.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.96.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.246.120.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.122.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.124.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.128.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.246.144.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.150.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.246.152.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.246.160.0/19" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.246.192.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "47.250.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.252.0.0/15" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "47.254.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "49.0.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "49.128.198.0/24" # AS21859, Zenlayer Inc, US, hosting
    "50.114.54.0/24" # AS21859, Zenlayer Inc, US, hosting
    "50.114.60.0/24" # AS21859, Zenlayer Inc, US, hosting
    "50.114.73.0/24" # AS21859, Zenlayer Inc, US, hosting
    "50.114.196.0/23" # AS21859, Zenlayer Inc, US, hosting
    "50.114.199.0/24" # AS21859, Zenlayer Inc, US, hosting
    "50.114.200.0/23" # AS21859, Zenlayer Inc, US, hosting
    "50.114.248.0/22" # AS21859, Zenlayer Inc, US, hosting
    "51.8.102.0/24" # AS8075, Microsoft Corporation, US, cloud
    "51.8.155.32/27" # AS8075, Microsoft Corporation, US, cloud
    "51.8.155.64/27" # AS8075, Microsoft Corporation, US, cloud
    "51.8.155.112/28" # AS8075, Microsoft Corporation, US, cloud
    "51.194.215.0/24" # AS21859, Zenlayer Inc, US, hosting
    "51.222.0.0/16" # AS16276, OVH SAS, FR, hosting
    "51.241.127.0/24" # AS21859, Zenlayer Inc, US, hosting
    "52.148.129.32/28" # AS8075, Microsoft Corporation, US, cloud
    "52.154.22.48/28" # AS8075, Microsoft Corporation, US, cloud
    "52.156.77.144/28" # AS8075, Microsoft Corporation, US, cloud
    "52.159.227.32/27" # AS8075, Microsoft Corporation, US, cloud
    "52.159.249.96/28" # AS8075, Microsoft Corporation, US, cloud
    "52.165.212.16/28" # AS8075, Microsoft Corporation, US, cloud
    "52.165.212.32/27" # AS8075, Microsoft Corporation, US, cloud
    "52.172.129.160/28" # AS8075, Microsoft Corporation, US, cloud
    "52.173.123.0/28" # AS8075, Microsoft Corporation, US, cloud
    "52.173.219.96/27" # AS8075, Microsoft Corporation, US, cloud
    "52.173.221.16/28" # AS8075, Microsoft Corporation, US, cloud
    "52.173.221.176/28" # AS8075, Microsoft Corporation, US, cloud
    "52.173.221.208/28" # AS8075, Microsoft Corporation, US, cloud
    "52.173.234.16/28" # AS8075, Microsoft Corporation, US, cloud
    "52.173.234.80/28" # AS8075, Microsoft Corporation, US, cloud
    "52.173.235.80/28" # AS8075, Microsoft Corporation, US, cloud
    "52.176.139.176/28" # AS8075, Microsoft Corporation, US, cloud
    "52.187.246.128/28" # AS8075, Microsoft Corporation, US, cloud
    "52.190.137.16/28" # AS8075, Microsoft Corporation, US, cloud
    "52.190.137.144/28" # AS8075, Microsoft Corporation, US, cloud
    "52.190.139.48/28" # AS8075, Microsoft Corporation, US, cloud
    "52.190.142.64/28" # AS8075, Microsoft Corporation, US, cloud
    "52.190.190.16/28" # AS8075, Microsoft Corporation, US, cloud
    "52.225.75.208/28" # AS8075, Microsoft Corporation, US, cloud
    "52.230.152.0/24" # AS8075, Microsoft Corporation, US, cloud
    "52.230.163.32/28" # AS8075, Microsoft Corporation, US, cloud
    "52.230.164.48/28" # AS8075, Microsoft Corporation, US, cloud
    "52.230.164.160/27" # AS8075, Microsoft Corporation, US, cloud
    "52.231.30.48/28" # AS8075, Microsoft Corporation, US, cloud
    "52.231.34.176/28" # AS8075, Microsoft Corporation, US, cloud
    "52.231.39.144/28" # AS8075, Microsoft Corporation, US, cloud
    "52.231.39.192/28" # AS8075, Microsoft Corporation, US, cloud
    "52.231.49.48/28" # AS8075, Microsoft Corporation, US, cloud
    "52.231.50.64/28" # AS8075, Microsoft Corporation, US, cloud
    "52.233.106.0/24" # AS8075, Microsoft Corporation, US, cloud
    "52.234.32.208/28" # AS8075, Microsoft Corporation, US, cloud
    "52.236.94.144/28" # AS8075, Microsoft Corporation, US, cloud
    "52.242.132.224/27" # AS8075, Microsoft Corporation, US, cloud
    "52.242.245.208/28" # AS8075, Microsoft Corporation, US, cloud
    "52.252.113.240/28" # AS8075, Microsoft Corporation, US, cloud
    "52.255.109.0/28" # AS8075, Microsoft Corporation, US, cloud
    "52.255.109.80/28" # AS8075, Microsoft Corporation, US, cloud
    "52.255.109.96/27" # AS8075, Microsoft Corporation, US, cloud
    "52.255.109.128/27" # AS8075, Microsoft Corporation, US, cloud
    "52.255.111.0/26" # AS8075, Microsoft Corporation, US, cloud
    "52.255.111.64/27" # AS8075, Microsoft Corporation, US, cloud
    "52.255.111.112/28" # AS8075, Microsoft Corporation, US, cloud
    "57.13.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.16.0.0/14" # AS8070, Microsoft Corporation, US, cloud
    "57.27.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.33.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.36.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.41.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.42.0.0/15" # AS8075, Microsoft Corporation, US, cloud
    "57.44.0.0/15" # AS8075, Microsoft Corporation, US, cloud
    "57.46.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.49.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.50.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.52.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.54.0.0/15" # AS8075, Microsoft Corporation, US, cloud
    "57.61.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.62.0.0/15" # AS8075, Microsoft Corporation, US, cloud
    "57.64.0.0/15" # AS16509, Amazon.com, Inc, US, cloud
    "57.71.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.75.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.76.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.80.0.0/15" # AS16509, Amazon.com, Inc, US, cloud
    "57.84.0.0/15" # AS16509, Amazon.com, Inc, US, cloud
    "57.87.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.88.0.0/15" # AS16509, Amazon.com, Inc, US, cloud
    "57.91.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.93.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.94.0.0/15" # AS16509, Amazon.com, Inc, US, cloud
    "57.99.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.100.0.0/15" # AS16509, Amazon.com, Inc, US, cloud
    "57.104.0.0/13" # AS16509, Amazon.com, Inc, US, cloud
    "57.139.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.140.170.0/23" # AS396982, Google LLC, US, cloud
    "57.140.172.0/22" # AS396982, Google LLC, US, cloud
    "57.140.184.0/22" # AS396982, Google LLC, US, cloud
    "57.140.188.0/23" # AS396982, Google LLC, US, cloud
    "57.140.192.0/18" # AS19527, Google LLC, US, cloud (and 1 more)
    "57.141.0.0/24" # AS32934, Facebook, Inc, US, company
    "57.141.2.0/23" # AS32934, Facebook, Inc, US, company
    "57.141.4.0/23" # AS32934, Facebook, Inc, US, company
    "57.141.6.0/24" # AS32934, Facebook, Inc, US, company
    "57.141.8.0/24" # AS32934, Facebook, Inc, US, company
    "57.141.10.0/24" # AS32934, Facebook, Inc, US, company
    "57.141.12.0/23" # AS32934, Facebook, Inc, US, company
    "57.141.14.0/24" # AS32934, Facebook, Inc, US, company
    "57.141.16.0/22" # AS32934, Facebook, Inc, US, company
    "57.141.20.0/24" # AS32934, Facebook, Inc, US, company
    "57.141.22.0/24" # AS32934, Facebook, Inc, US, company
    "57.141.24.0/24" # AS32934, Facebook, Inc, US, company
    "57.144.0.0/14" # AS32934, Facebook, Inc, US, company
    "57.150.0.0/15" # AS8075, Microsoft Corporation, US, cloud
    "57.152.0.0/13" # AS8075, Microsoft Corporation, US, cloud
    "57.160.0.0/12" # AS8075, Microsoft Corporation, US, cloud
    "57.180.0.0/14" # AS16509, Amazon.com, Inc, US, cloud
    "57.184.0.0/15" # AS8075, Microsoft Corporation, US, cloud
    "57.192.0.0/15" # AS8075, Microsoft Corporation, US, cloud (and 1 more)
    "57.196.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.198.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.201.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.204.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.226.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.239.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.240.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.243.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.244.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "57.246.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.248.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "57.251.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "59.82.136.0/23" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "61.91.194.0/24" # AS21859, Zenlayer Inc, US, hosting
    "62.245.0.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "64.63.0.0/18" # AS13414, Twitter Inc, US, company
    "64.72.226.0/24" # AS912, Hut 8 Mining Corp, CA, hosting
    "64.81.188.0/24" # AS21859, Zenlayer Inc, US, hosting
    "64.204.164.0/24" # AS21859, Zenlayer Inc, US, hosting
    "64.205.183.0/24" # AS21859, Zenlayer Inc, US, hosting
    "64.253.92.0/24" # AS21859, Zenlayer Inc, US, hosting
    "65.255.32.0/20" # AS21859, Zenlayer Inc, US, hosting
    "66.78.36.0/23" # AS21859, Zenlayer Inc, US, hosting
    "66.92.246.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.92.255.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.93.56.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.167.144.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.167.151.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.167.201.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.167.204.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.253.17.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.253.18.0/23" # AS21859, Zenlayer Inc, US, hosting
    "66.253.20.0/22" # AS21859, Zenlayer Inc, US, hosting
    "66.253.25.0/24" # AS21859, Zenlayer Inc, US, hosting
    "66.253.26.0/23" # AS21859, Zenlayer Inc, US, hosting
    "66.253.28.0/22" # AS21859, Zenlayer Inc, US, hosting
    "67.227.68.0/24" # AS21859, Zenlayer Inc, US, hosting
    "67.227.78.0/24" # AS21859, Zenlayer Inc, US, hosting
    "68.154.28.96/28" # AS8075, Microsoft Corporation, US, cloud
    "68.165.104.0/24" # AS21859, Zenlayer Inc, US, hosting
    "68.218.30.112/28" # AS8075, Microsoft Corporation, US, cloud
    "68.220.57.64/28" # AS8075, Microsoft Corporation, US, cloud
    "68.220.57.96/28" # AS8075, Microsoft Corporation, US, cloud
    "68.221.67.160/27" # AS8075, Microsoft Corporation, US, cloud
    "68.221.67.192/26" # AS8075, Microsoft Corporation, US, cloud
    "68.221.75.16/28" # AS8075, Microsoft Corporation, US, cloud
    "69.12.56.0/21" # AS63179, Twitter Inc, US, company
    "69.17.4.0/23" # AS21859, Zenlayer Inc, US, hosting
    "69.17.7.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.17.11.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.17.12.0/22" # AS21859, Zenlayer Inc, US, hosting
    "69.17.69.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.17.70.0/23" # AS21859, Zenlayer Inc, US, hosting
    "69.17.99.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.17.101.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.28.48.0/20" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "69.33.118.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.33.180.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.63.176.0/20" # AS32934, Facebook, Inc, US, company
    "69.165.77.0/24" # AS21859, Zenlayer Inc, US, hosting
    "69.171.224.0/19" # AS32934, Facebook, Inc, US, company
    "69.195.160.0/19" # AS13335, Cloudflare, Inc, US, cloud
    "74.7.35.48/28" # AS8075, Microsoft Corporation, US, cloud
    "74.7.35.112/28" # AS8075, Microsoft Corporation, US, cloud
    "74.7.36.64/27" # AS8075, Microsoft Corporation, US, cloud
    "74.7.36.96/28" # AS8075, Microsoft Corporation, US, cloud
    "74.7.175.128/25" # AS8075, Microsoft Corporation, US, cloud
    "74.7.227.0/24" # AS8075, Microsoft Corporation, US, cloud
    "74.7.228.0/23" # AS8075, Microsoft Corporation, US, cloud
    "74.7.230.0/25" # AS8075, Microsoft Corporation, US, cloud
    "74.7.241.0/24" # AS8075, Microsoft Corporation, US, cloud
    "74.7.242.0/23" # AS8075, Microsoft Corporation, US, cloud
    "74.7.244.0/25" # AS8075, Microsoft Corporation, US, cloud
    "74.119.76.0/22" # AS32934, Facebook, Inc, US, company
    "74.226.253.160/28" # AS8075, Microsoft Corporation, US, cloud
    "74.248.16.80/28" # AS8075, Microsoft Corporation, US, cloud
    "74.249.86.176/28" # AS8075, Microsoft Corporation, US, cloud
    "77.67.17.0/24" # AS21859, Zenlayer Inc, US, hosting
    "77.75.194.0/24" # AS21859, Zenlayer Inc, US, hosting
    "77.111.108.0/24" # AS45960, YTL COMMUNICATIONS SDN BHD, MY, isp
    "78.46.174.128/27" # AS24940, Hetzner Online GmbH, DE, hosting
    "78.108.218.142/32" # AS397032, SPARKED HOST LLC, US, hosting
    "80.238.128.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.164.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.168.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.176.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.180.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.183.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.184.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.190.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "80.238.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "82.21.111.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.22.162.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.22.193.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.22.196.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.23.171.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.25.35.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.26.87.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.26.196.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.27.108.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.27.124.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.27.129.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.27.197.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.29.41.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.38.100.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.38.200.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.39.114.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.39.148.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.39.188.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.39.208.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.40.48.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.40.59.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.41.99.0/24" # AS21859, Zenlayer Inc, US, hosting
    "82.41.130.0/24" # AS213169, Catixs-Edge Catixs Ltd, GB, hosting
    "82.47.29.0/24" # AS21859, Zenlayer Inc, US, hosting
    "83.101.0.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.8.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.16.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.32.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.48.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.56.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.64.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.80.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.88.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.96.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "83.101.116.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "84.32.39.0/24" # AS21859, Zenlayer Inc, US, hosting
    "84.75.215.0/24" # AS21859, Zenlayer Inc, US, hosting
    "84.75.216.0/24" # AS21859, Zenlayer Inc, US, hosting
    "85.189.5.0/24" # AS21859, Zenlayer Inc, US, hosting
    "85.189.11.0/24" # AS21859, Zenlayer Inc, US, hosting
    "85.208.96.0/23" # AS209366, SEMrush CY LTD, CY, crawler
    "85.208.99.0/24" # AS209366, SEMrush CY LTD, CY, crawler
    "85.237.211.0/24" # AS21859, Zenlayer Inc, US, hosting
    "86.229.101.232/32" # AS3215, Orange S.A, FR, isp
    "87.119.12.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "88.19.36.168/32" # AS3352, Telefonica_de_EspaNa TELEFONICA DE ESPANA S.A.U, ES, isp
    "88.190.111.128/32" # AS12322, Free SAS, FR, isp
    "89.21.87.0/24" # AS21859, Zenlayer Inc, US, hosting
    "89.23.66.0/24" # AS21859, Zenlayer Inc, US, hosting
    "89.37.196.0/24" # AS21859, Zenlayer Inc, US, hosting
    "89.106.23.0/24" # AS21859, Zenlayer Inc, US, hosting
    "89.150.192.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "89.150.240.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "91.124.15.0/24" # AS21859, Zenlayer Inc, US, hosting
    "91.206.2.0/24" # AS21859, Zenlayer Inc, US, hosting
    "94.45.160.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "94.74.64.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "94.154.120.0/24" # AS21859, Zenlayer Inc, US, hosting
    "94.229.215.0/24" # AS21859, Zenlayer Inc, US, hosting
    "94.244.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "95.155.130.0/24" # AS21859, Zenlayer Inc, US, hosting
    "95.169.164.0/24" # AS21859, Zenlayer Inc, US, hosting
    "95.173.53.0/24" # AS21859, Zenlayer Inc, US, hosting
    "95.173.61.0/24" # AS21859, Zenlayer Inc, US, hosting
    "95.214.177.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.96.192.0/20" # AS21859, Zenlayer Inc, US, hosting
    "98.96.208.0/21" # AS21859, Zenlayer Inc, US, hosting
    "98.96.216.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.96.220.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.96.222.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.96.224.0/21" # AS21859, Zenlayer Inc, US, hosting (and 2 more)
    "98.96.234.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.96.236.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.96.240.0/21" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "98.96.251.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.96.252.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.98.0.0/21" # AS21859, Zenlayer Inc, US, hosting
    "98.98.9.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.10.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.12.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.98.16.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.98.21.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.22.0/23" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "98.98.24.0/21" # AS21859, Zenlayer Inc, US, hosting
    "98.98.32.0/19" # AS21859, Zenlayer Inc, US, hosting
    "98.98.64.0/19" # AS21859, Zenlayer Inc, US, hosting
    "98.98.96.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.99.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.100.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.102.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.104.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.98.110.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.112.0/20" # AS21859, Zenlayer Inc, US, hosting
    "98.98.128.0/19" # AS21859, Zenlayer Inc, US, hosting (and 2 more)
    "98.98.162.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.164.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.98.168.0/21" # AS21859, Zenlayer Inc, US, hosting
    "98.98.178.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.182.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.185.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.186.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.189.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.190.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.192.0/19" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "98.98.225.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.226.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.228.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.232.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.235.0/24" # AS21859, Zenlayer Inc, US, hosting
    "98.98.236.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.98.240.0/22" # AS21859, Zenlayer Inc, US, hosting
    "98.98.244.0/23" # AS21859, Zenlayer Inc, US, hosting
    "98.98.248.0/21" # AS21859, Zenlayer Inc, US, hosting
    "100.24.0.0/13" # AS14618, Amazon.com, Inc, US, cloud
    "101.33.12.0/22" # AS21859, Zenlayer Inc, US, hosting
    "101.44.0.0/16" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.46.0.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.46.64.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.46.128.0/17" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.55.23.0/24" # AS21859, Zenlayer Inc, US, hosting
    "102.132.96.0/19" # AS32934, Facebook, Inc, US, company (and 1 more)
    "102.177.183.0/24" # AS21859, Zenlayer Inc, US, hosting
    "102.221.188.0/22" # AS63293, Facebook, Inc, US, company
    "103.4.96.0/22" # AS32934, Facebook, Inc, US, company
    "103.6.228.0/22" # AS139259, ADC GROUP CO.,LIMITED, HK, hosting (and 1 more)
    "103.21.138.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.38.255.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.39.110.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.40.100.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "103.49.128.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.71.153.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.81.186.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "103.82.168.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.82.171.0/24" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "103.99.63.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.100.171.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.102.134.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.116.148.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.122.176.0/22" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "103.123.242.0/23" # AS21859, Zenlayer Inc, US, hosting
    "103.135.210.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "103.146.83.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.149.156.0/23" # AS21859, Zenlayer Inc, US, hosting
    "103.155.86.0/23" # AS21859, Zenlayer Inc, US, hosting
    "103.155.100.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.156.78.0/23" # AS21859, Zenlayer Inc, US, hosting
    "103.188.121.0/24" # AS24162, Mingxi Technology Co., Ltd, TW, unknown
    "103.193.125.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.193.126.0/23" # AS21859, Zenlayer Inc, US, hosting
    "103.206.20.0/22" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "103.207.165.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.212.117.163/32" # AS17882, UNIVISION LLC, MN, isp
    "103.215.0.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "103.215.3.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "103.215.125.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.215.126.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.225.84.0/22" # AS21859, Zenlayer Inc, US, hosting
    "103.229.117.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.237.100.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.239.103.0/24" # AS62610, Zenlayer Inc, US, hosting
    "103.240.156.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "103.242.0.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.246.228.0/22" # AS142014, MARVEL LINK LIMITED, HK, hosting
    "103.249.105.0/24" # AS21859, Zenlayer Inc, US, hosting
    "103.252.112.0/22" # AS13414, Twitter Inc, US, company
    "103.255.60.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "104.166.128.0/19" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "104.166.160.0/20" # AS21859, Zenlayer Inc, US, hosting
    "104.166.176.0/22" # AS21859, Zenlayer Inc, US, hosting
    "104.166.182.0/23" # AS21859, Zenlayer Inc, US, hosting
    "104.166.184.0/21" # AS21859, Zenlayer Inc, US, hosting
    "104.208.0.0/13" # AS8075, Microsoft Corporation, US, cloud
    "104.218.160.0/21" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud (and 2 more)
    "104.234.11.0/24" # AS21859, Zenlayer Inc, US, hosting
    "104.234.86.0/24" # AS21859, Zenlayer Inc, US, hosting
    "104.234.161.0/24" # AS21859, Zenlayer Inc, US, hosting
    "104.234.211.0/24" # AS21859, Zenlayer Inc, US, hosting
    "104.244.40.0/21" # AS13414, Twitter Inc, US, company (and 1 more)
    "104.250.45.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.20.236.150/32" # AS14618, Amazon.com, Inc, US, cloud
    "107.148.160.0/19" # AS21859, Zenlayer Inc, US, hosting
    "107.149.31.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.149.34.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.149.60.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.150.113.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.150.114.0/23" # AS21859, Zenlayer Inc, US, hosting
    "107.150.116.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.151.128.0/18" # AS21859, Zenlayer Inc, US, hosting (and 3 more)
    "107.151.221.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.151.235.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.151.252.0/23" # AS62610, Zenlayer Inc, US, hosting
    "107.155.0.0/18" # AS21859, Zenlayer Inc, US, hosting (and 3 more)
    "107.158.45.0/24" # AS21859, Zenlayer Inc, US, hosting
    "107.173.160.128/26" # AS36352, HostPapa, US, hosting
    "108.61.0.0/16" # AS20473, The Constant Company, LLC, US, hosting
    "108.165.50.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.52.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.55.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.59.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.80.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.91.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.97.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.98.0/23" # AS21859, Zenlayer Inc, US, hosting
    "108.165.104.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.107.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.110.0/23" # AS21859, Zenlayer Inc, US, hosting
    "108.165.116.0/22" # AS21859, Zenlayer Inc, US, hosting
    "108.165.124.0/22" # AS21859, Zenlayer Inc, US, hosting
    "108.165.129.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.130.0/23" # AS21859, Zenlayer Inc, US, hosting
    "108.165.132.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.137.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.138.0/23" # AS21859, Zenlayer Inc, US, hosting
    "108.165.141.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.143.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.148.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.156.0/23" # AS21859, Zenlayer Inc, US, hosting
    "108.165.158.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.196.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.198.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.215.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.221.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.165.229.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.186.33.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.186.75.0/24" # AS21859, Zenlayer Inc, US, hosting
    "108.186.133.0/24" # AS21859, Zenlayer Inc, US, hosting
    "109.105.208.0/22" # AS21859, Zenlayer Inc, US, hosting
    "109.122.0.0/24" # AS21859, Zenlayer Inc, US, hosting
    "109.175.107.225/32" # AS9146, BH Telecom d.d. Sarajevo, BA, isp
    "110.41.208.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.41.210.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.76.21.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "110.76.23.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "110.238.64.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.96.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.98.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.100.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.104.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.112.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.239.64.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.239.188.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "111.91.0.0/17" # AS136907, HUAWEI CLOUDS, HK, cloud
    "111.119.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "112.196.200.0/24" # AS21859, Zenlayer Inc, US, hosting
    "114.114.112.0/21" # AS21859, Zenlayer Inc, US, hosting
    "114.119.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "115.30.32.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "115.167.44.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "116.199.152.0/22" # AS21859, Zenlayer Inc, US, hosting
    "116.251.64.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "101.1.0.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.2.172.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.32.0.0/18" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.64.0/20" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.94.0/23" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.96.0/19" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.128.0/18" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.192.0/19" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.224.0/22" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.238.0/23" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.32.240.0/20" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.12.0/22" # AS21859, Zenlayer Inc, US, hosting
    "101.33.17.0/24" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.32.0/21" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.42.0/23" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.44.0/22" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.48.0/21" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.56.0/22" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.64.0/18" # AS132203, TENCENT-NET-AP-CN, CN, cloud
    "101.33.128.0/17" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud (and 1 more)
    "101.34.0.0/15" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "101.36.64.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.36.96.0/19" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.36.192.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.36.224.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.36.240.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.37.0.0/16" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "101.42.0.0/15" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "101.44.0.0/16" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.45.0.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.2.0/23" # AS396986, Bytedance Inc, US, company
    "101.45.4.0/23" # AS396986, Bytedance Inc, US, company
    "101.45.6.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.8.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.11.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.12.0/22" # AS396986, Bytedance Inc, US, company
    "101.45.16.0/22" # AS396986, Bytedance Inc, US, company
    "101.45.20.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.23.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.25.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.27.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.28.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.199.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.202.0/24" # AS396986, Bytedance Inc, US, company
    "101.45.236.0/22" # AS396986, Bytedance Inc, US, company
    "101.45.255.0/24" # AS150436, Byteplus Pte. Ltd, SG, cloud
    "101.46.0.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.46.64.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.46.128.0/17" # AS136907, HUAWEI CLOUDS, HK, cloud
    "101.47.0.0/18" # AS150436, Byteplus Pte. Ltd, SG, cloud
    "101.47.64.0/19" # AS150436, Byteplus Pte. Ltd, SG, cloud (and 1 more)
    "101.47.96.0/22" # AS150436, Byteplus Pte. Ltd, SG, cloud
    "101.47.100.0/23" # AS150436, Byteplus Pte. Ltd, SG, cloud
    "101.47.128.0/18" # AS150436, Byteplus Pte. Ltd, SG, cloud
    "101.50.56.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.52.232.0/23" # AS4816, CHINANET-IDC-GD, CN, hosting
    "101.52.236.0/22" # AS4816, CHINANET-IDC-GD, CN, hosting
    "101.53.100.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.55.23.0/24" # AS21859, Zenlayer Inc, US, hosting
    "101.128.0.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.132.0.0/15" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "101.197.0.0/16" # AS55992, Beijing Qihu Technology Company Limited, CN, cloud
    "101.198.0.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.198.4.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.198.160.0/19" # AS55992, Beijing Qihu Technology Company Limited, CN, cloud
    "101.198.192.0/22" # AS55992, Beijing Qihu Technology Company Limited, CN, cloud
    "101.198.196.0/24" # AS55992, Beijing Qihu Technology Company Limited, CN, cloud
    "101.198.198.0/23" # AS55992, Beijing Qihu Technology Company Limited, CN, cloud
    "101.198.200.0/21" # AS55992, Beijing Qihu Technology Company Limited, CN, cloud
    "101.198.208.0/20" # AS55992, Beijing Qihu Technology Company Limited, CN, cloud
    "101.199.112.0/24" # AS141679, CHINATELECOM-IDC-BTHBD-AP, CN, hosting
    "101.200.0.0/15" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "101.203.172.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.234.76.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.236.128.0/17" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.237.33.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.237.34.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.237.36.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.237.40.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.237.128.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.237.228.0/23" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.232.0/21" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.240.0/23" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.242.0/24" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.247.0/24" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.248.0/23" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.251.0/24" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.252.0/24" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.237.254.0/23" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "101.245.0.0/17" # AS55990, Huawei Cloud Service data center, CN, cloud
    "101.245.128.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "101.245.160.0/20" # AS55990, Huawei Cloud Service data center, CN, cloud
    "101.245.176.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "101.251.0.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "101.251.160.0/20" # AS133775, CHINATELECOM-Fujian-Xiamen-IDC1, CN, hosting
    "101.251.176.0/22" # AS133775, CHINATELECOM-Fujian-Xiamen-IDC1, CN, hosting
    "101.251.195.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.202.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.204.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.208.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.227.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.229.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.232.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.236.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.239.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.240.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.242.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.244.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.247.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.248.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.251.251.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.0.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.32.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.64.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.96.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.98.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.100.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.104.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.112.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "101.254.128.0/17" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.0.4.0/22" # AS141679, CHINATELECOM-IDC-BTHBD-AP, CN, hosting (and 1 more)
    "106.2.37.0/24" # AS45062, Netease-Network, CN, cloud
    "106.2.40.0/23" # AS45062, Netease-Network, CN, cloud
    "106.2.42.0/24" # AS45062, Netease-Network, CN, cloud
    "106.2.45.0/24" # AS45062, Netease-Network, CN, cloud
    "106.2.46.0/23" # AS45062, Netease-Network, CN, cloud
    "106.2.48.0/23" # AS45062, Netease-Network, CN, cloud
    "106.2.51.0/24" # AS45062, Netease-Network, CN, cloud
    "106.2.52.0/22" # AS45062, Netease-Network, CN, cloud
    "106.2.56.0/22" # AS45062, Netease-Network, CN, cloud
    "106.2.62.0/23" # AS45062, Netease-Network, CN, cloud
    "106.2.64.0/20" # AS45062, Netease-Network, CN, cloud
    "106.2.81.0/24" # AS45062, Netease-Network, CN, cloud
    "106.2.82.0/23" # AS45062, Netease-Network, CN, cloud
    "106.2.89.0/24" # AS45062, Netease-Network, CN, cloud
    "106.2.92.0/22" # AS45062, Netease-Network, CN, cloud
    "106.2.96.0/24" # AS45062, Netease-Network, CN, cloud
    "106.2.100.0/22" # AS45062, Netease-Network, CN, cloud
    "106.2.104.0/21" # AS45062, Netease-Network, CN, cloud
    "106.2.112.0/21" # AS45062, Netease-Network, CN, cloud
    "106.2.128.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.2.144.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.2.152.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.2.156.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.0.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.80.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.88.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.128.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.136.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.138.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.140.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.152.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.3.192.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.11.0.0/16" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "106.12.0.0/17" # AS38365, Beijing Baidu Netcom Science and Technology Co., Ltd, CN, cloud
    "106.12.128.0/18" # AS38365, Beijing Baidu Netcom Science and Technology Co., Ltd, CN, cloud
    "106.12.192.0/19" # AS38365, Beijing Baidu Netcom Science and Technology Co., Ltd, CN, cloud
    "106.12.224.0/20" # AS38365, Beijing Baidu Netcom Science and Technology Co., Ltd, CN, cloud
    "106.12.240.0/21" # AS38365, Beijing Baidu Netcom Science and Technology Co., Ltd, CN, cloud
    "106.12.250.0/23" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting
    "106.12.252.0/23" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "106.12.254.0/24" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "106.13.0.0/16" # AS38365, Beijing Baidu Netcom Science and Technology Co., Ltd, CN, cloud (and 3 more)
    "106.14.0.0/15" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "106.37.72.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.38.138.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.38.176.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting (and 1 more)
    "106.38.192.0/18" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.39.160.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "106.39.192.0/18" # AS23724, IDC, China Telecommunications Corporation, CN, hosting (and 1 more)
    "106.48.0.0/19" # AS9009, M247 Europe SRL, RO, hosting
    "106.48.128.0/17" # AS9009, M247 Europe SRL, RO, hosting
    "106.49.0.0/18" # AS9009, M247 Europe SRL, RO, hosting
    "106.49.128.0/17" # AS9009, M247 Europe SRL, RO, hosting
    "106.52.0.0/14" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "106.56.217.0/24" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "106.56.218.0/23" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "106.60.56.0/21" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "106.60.64.0/19" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "106.63.0.0/17" # AS141679, CHINATELECOM-IDC-BTHBD-AP, CN, hosting (and 1 more)
    "106.225.128.0/17" # AS134238, CHINANET Jiangx province IDC network, CN, hosting (and 1 more)
    "106.226.240.0/22" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "106.226.244.0/23" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "106.227.0.0/18" # AS148969, CHINANET-JIANGXI-LINKONG-IDC, CN, hosting (and 2 more)
    "106.227.64.0/19" # AS149837, ChinaNet-JX-Yunhe-IDC, CN, hosting
    "106.227.96.0/21" # AS148969, CHINANET-JIANGXI-LINKONG-IDC, CN, hosting
    "106.227.200.0/22" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "110.17.171.0/24" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.18.32.0/20" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.18.56.0/22" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.18.80.0/21" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.18.198.0/23" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.18.236.0/22" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.18.248.0/21" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.19.4.0/24" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.19.92.0/24" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.19.100.0/22" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.19.112.0/20" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "110.40.128.0/17" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "110.41.0.0/16" # AS55990, Huawei Cloud Service data center, CN, cloud (and 1 more)
    "110.42.0.0/16" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting (and 1 more)
    "110.43.0.0/18" # AS59019, Beijing Kingsoft Cloud Internet Technology Co., Ltd, CN, cloud (and 1 more)
    "110.43.64.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting (and 1 more)
    "110.43.96.0/20" # AS141679, CHINATELECOM-IDC-BTHBD-AP, CN, hosting
    "110.43.120.0/21" # AS59019, Beijing Kingsoft Cloud Internet Technology Co., Ltd, CN, cloud
    "110.43.160.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting (and 1 more)
    "110.43.192.0/18" # AS23724, IDC, China Telecommunications Corporation, CN, hosting (and 2 more)
    "110.166.64.0/20" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "110.167.163.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "110.167.164.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "110.167.255.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "110.173.8.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "110.173.16.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "110.173.32.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "110.173.192.0/19" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "110.185.100.0/22" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "110.185.104.0/21" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "110.185.112.0/20" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "110.185.184.0/22" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "110.188.0.0/24" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "110.188.2.0/23" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "110.188.20.0/22" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "110.188.24.0/22" # AS139220, Sichuan Chuanxn IDC, CN, hosting
    "110.188.28.0/23" # AS139220, Sichuan Chuanxn IDC, CN, hosting
    "110.232.149.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.2.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.4.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.8.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.16.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.20.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.22.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.26.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.28.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.64.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.96.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.98.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.100.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.104.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.112.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.238.128.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.152.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.224.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.242.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.244.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "110.238.248.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.8.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.12.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.14.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.18.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.20.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.24.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.27.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.28.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.30.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.36.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.40.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.64.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.239.144.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "110.239.188.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "110.239.224.0/19" # AS16509, Amazon.com, Inc, US, cloud
    "111.9.125.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "111.9.246.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "111.19.144.0/21" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.19.152.0/23" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.19.154.0/24" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.20.4.0/22" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.20.8.0/21" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.20.19.0/24" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.20.20.0/22" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.20.24.0/21" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.20.240.0/20" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "111.170.0.0/18" # AS151185, CT-XIANGYANG-IDC2, CN, hosting
    "111.170.128.0/19" # AS151185, CT-XIANGYANG-IDC2, CN, hosting
    "111.170.160.0/20" # AS151185, CT-XIANGYANG-IDC2, CN, hosting
    "111.170.232.0/23" # AS151185, CT-XIANGYANG-IDC2, CN, hosting
    "111.172.0.0/24" # AS58563, CHINANET Hubei province network, CN, hosting
    "111.172.192.0/21" # AS138982, Hubei Jiangxia IDC, CN, hosting
    "111.172.204.0/24" # AS138982, Hubei Jiangxia IDC, CN, hosting
    "111.172.208.0/22" # AS58563, CHINANET Hubei province network, CN, hosting
    "111.172.216.0/22" # AS138982, Hubei Jiangxia IDC, CN, hosting
    "111.172.224.0/19" # AS138982, Hubei Jiangxia IDC, CN, hosting
    "111.173.80.0/22" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.173.89.0/24" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.173.104.0/22" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.173.116.0/22" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.174.0.0/20" # AS136194, CHINATELECOM-HUBEI-HUANGSHI-IDC, CN, hosting
    "111.174.60.0/22" # AS136194, CHINATELECOM-HUBEI-HUANGSHI-IDC, CN, hosting
    "111.177.0.0/19" # AS136192, CHINATELECOM-HUBEI-XIANGYANG-IDC, CN, hosting
    "111.177.32.0/20" # AS136192, CHINATELECOM-HUBEI-XIANGYANG-IDC, CN, hosting
    "111.178.233.0/24" # AS136194, CHINATELECOM-HUBEI-HUANGSHI-IDC, CN, hosting
    "111.180.136.0/22" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.180.144.0/20" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.180.184.0/21" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.180.192.0/20" # AS148981, CHINANET-HUBEI-SHIYAN-IDC, CN, hosting
    "111.221.16.0/21" # AS8075, Microsoft Corporation, US, cloud
    "111.221.24.0/22" # AS8075, Microsoft Corporation, US, cloud
    "111.221.29.0/24" # AS8075, Microsoft Corporation, US, cloud
    "111.221.30.0/23" # AS8075, Microsoft Corporation, US, cloud
    "111.221.64.0/18" # AS8075, Microsoft Corporation, US, cloud
    "111.223.12.0/22" # AS63567, Suqian Pugongying Network Service Co.,Ltd, CN, hosting
    "111.228.0.0/18" # AS141679, CHINATELECOM-IDC-BTHBD-AP, CN, hosting
    "111.228.80.0/22" # AS134761, CHINANET NINGXIA province ZHONGWEI IDC network, CN, hosting
    "111.229.0.0/16" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "111.230.0.0/15" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "111.235.156.0/22" # AS58519, Cloud Computing Corporation, CN, hosting
    "112.18.156.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.18.248.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.19.0.0/20" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.19.142.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.19.192.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.19.241.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.19.242.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.45.24.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.45.32.0/20" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.45.112.0/20" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.45.188.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "112.46.0.0/19" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "112.46.48.0/22" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "112.46.224.0/21" # AS140105, Shaanxi Mobile Communication Company Limited, CN, hosting
    "112.196.200.0/24" # AS21859, Zenlayer Inc, US, hosting
    "112.196.219.0/24" # AS135377, UCLOUD INFORMATION TECHNOLOGY (HK) LIMITED, HK, cloud
    "113.12.80.0/22" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "113.12.84.0/24" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "113.13.16.0/22" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting (and 1 more)
    "113.14.96.0/23" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "113.14.98.0/24" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "113.15.57.0/24" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "113.16.192.0/21" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "113.16.204.0/22" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "113.16.208.0/21" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "113.17.140.0/23" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "113.17.168.0/21" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "113.17.184.0/23" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "113.21.92.0/24" # AS137263, NETEASE HONG KONG LIMITED, HK, cloud
    "113.44.0.0/16" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.0.0/18" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.64.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.96.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.102.0/23" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.104.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.112.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.120.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.45.128.0/17" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.46.0.0/16" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.0.0/18" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.64.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.96.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.104.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.108.0/23" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.110.0/24" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.112.0/20" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.128.0/18" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.200.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.216.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.232.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.47.240.0/20" # AS55990, Huawei Cloud Service data center, CN, cloud
    "113.48.127.0/24" # AS139587, CHINANET-Henan-Zhengzhou-Shujugang-IDC, CN, hosting
    "113.59.224.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "113.133.160.0/19" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "113.134.208.0/21" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "113.137.32.0/19" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "113.141.160.0/19" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "113.142.0.0/16" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting (and 1 more)
    "113.197.64.0/22" # AS8075, Microsoft Corporation, US, cloud
    "113.203.248.0/22" # AS396982, Google LLC, US, cloud
    "113.219.128.0/18" # AS63838, CT-HuNan-Hengyang-IDC, CN, hosting
    "113.219.192.0/19" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.219.224.0/21" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.219.232.0/23" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.219.234.0/24" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.219.237.0/24" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.219.238.0/23" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.219.240.0/20" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.64.0/22" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.68.0/24" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.70.0/23" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.72.0/21" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.80.0/20" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.97.0/24" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.98.0/23" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.100.0/22" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.104.0/23" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.106.0/24" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.109.0/24" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.110.0/23" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.240.112.0/20" # AS63835, CT-HuNan-Changsha-IDC, CN, hosting
    "113.249.68.0/22" # AS134420, Chongqing Telecom, CN, hosting
    "113.249.80.0/20" # AS134420, Chongqing Telecom, CN, hosting
    "113.249.96.0/19" # AS134420, Chongqing Telecom, CN, hosting
    "113.249.144.0/20" # AS134420, Chongqing Telecom, CN, hosting
    "113.250.0.0/20" # AS134420, Chongqing Telecom, CN, hosting
    "113.250.16.0/21" # AS134420, Chongqing Telecom, CN, hosting
    "113.250.24.0/23" # AS134420, Chongqing Telecom, CN, hosting
    "113.250.48.0/20" # AS134420, Chongqing Telecom, CN, hosting
    "113.250.80.0/21" # AS134420, Chongqing Telecom, CN, hosting
    "113.250.160.0/19" # AS134420, Chongqing Telecom, CN, hosting
    "114.55.0.0/16" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "114.56.0.0/14" # AS16509, Amazon.com, Inc, US, cloud
    "114.129.8.0/24" # AS9009, M247 Europe SRL, RO, hosting
    "114.132.0.0/16" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "114.215.0.0/16" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "114.219.141.0/24" # AS134770, CHINANET Jiangsu province Suzhou taihu IDC network, CN, hosting
    "114.221.144.0/21" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting
    "114.222.112.0/22" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting
    "114.230.12.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "114.230.22.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "114.230.25.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "114.230.85.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "114.230.90.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "114.230.92.0/22" # AS137697, CHINATELECOM-JiangSu-YangZhou-IDC, CN, hosting
    "114.230.136.0/22" # AS137697, CHINATELECOM-JiangSu-YangZhou-IDC, CN, hosting
    "114.230.152.0/22" # AS137697, CHINATELECOM-JiangSu-YangZhou-IDC, CN, hosting
    "114.230.172.0/22" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "114.230.196.0/22" # AS137697, CHINATELECOM-JiangSu-YangZhou-IDC, CN, hosting
    "114.230.204.0/22" # AS137697, CHINATELECOM-JiangSu-YangZhou-IDC, CN, hosting
    "114.230.212.0/22" # AS137697, CHINATELECOM-JiangSu-YangZhou-IDC, CN, hosting
    "114.230.220.0/22" # AS137697, CHINATELECOM-JiangSu-YangZhou-IDC, CN, hosting
    "114.230.228.0/22" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "114.230.232.0/21" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "115.28.0.0/15" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "115.30.32.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "115.32.0.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.32.0/20" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.52.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.56.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.64.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.104.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.112.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.120.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.32.128.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.33.0.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.33.64.0/18" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.33.128.0/20" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.42.47.0/24" # AS8075, Microsoft Corporation, US, cloud
    "115.153.228.0/24" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "115.159.0.0/16" # AS45090, Shenzhen Tencent Computer Systems Company Limited, CN, cloud
    "115.167.44.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "115.175.0.0/18" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.175.64.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.175.96.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.175.104.0/22" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.175.108.0/23" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.175.110.0/24" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.175.112.0/20" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.175.128.0/17" # AS55990, Huawei Cloud Service data center, CN, cloud
    "115.176.0.0/17" # AS16509, Amazon.com, Inc, US, cloud
    "115.176.192.0/18" # AS16509, Amazon.com, Inc, US, cloud
    "115.177.0.0/17" # AS16509, Amazon.com, Inc, US, cloud
    "115.177.128.0/18" # AS16509, Amazon.com, Inc, US, cloud
    "115.190.0.0/16" # AS137718, Beijing Volcano Engine Technology Co., Ltd, CN, cloud
    "115.191.0.0/18" # AS137718, Beijing Volcano Engine Technology Co., Ltd, CN, cloud
    "115.191.64.0/20" # AS137718, Beijing Volcano Engine Technology Co., Ltd, CN, cloud
    "115.220.0.0/20" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.223.0.0/19" # AS134771, CHINATELECOM-ZHEJIANG-WENZHOU-IDC, CN, hosting
    "115.223.32.0/22" # AS134771, CHINATELECOM-ZHEJIANG-WENZHOU-IDC, CN, hosting
    "115.223.38.0/23" # AS134771, CHINATELECOM-ZHEJIANG-WENZHOU-IDC, CN, hosting
    "115.223.41.0/24" # AS134771, CHINATELECOM-ZHEJIANG-WENZHOU-IDC, CN, hosting
    "115.223.42.0/23" # AS134771, CHINATELECOM-ZHEJIANG-WENZHOU-IDC, CN, hosting
    "115.223.44.0/22" # AS134771, CHINATELECOM-ZHEJIANG-WENZHOU-IDC, CN, hosting
    "115.223.48.0/20" # AS134771, CHINATELECOM-ZHEJIANG-WENZHOU-IDC, CN, hosting
    "115.227.0.0/19" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.227.32.0/20" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.227.48.0/21" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.228.155.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.228.156.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.228.158.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.230.124.0/22" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.8.0/21" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.16.0/22" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.20.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.22.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.24.0/21" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.32.0/20" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.231.70.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.72.0/22" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.77.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.78.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.80.0/22" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.231.84.0/23" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.231.86.0/24" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.231.89.0/24" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.231.90.0/23" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.231.92.0/22" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.231.97.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.99.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.100.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.105.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.110.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.128.0/18" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting (and 2 more)
    "115.231.216.0/21" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.224.0/21" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.232.0/22" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.236.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.231.239.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.233.23.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.233.91.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.233.92.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.233.144.0/24" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.233.246.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.16.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.18.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.20.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.23.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.59.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.76.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.96.0/19" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.128.0/19" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.236.185.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.0.0/19" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.54.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.72.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.76.0/22" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.100.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.112.0/20" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.129.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.138.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.144.0/22" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.148.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.154.0/23" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.157.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.164.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.168.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.170.0/23" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.177.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.184.0/22" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.189.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.190.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "115.238.192.0/22" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.238.197.0/24" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.238.198.0/23" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.238.200.0/21" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.238.208.0/20" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.238.229.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.230.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.232.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.236.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.239.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.238.240.0/20" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.239.196.0/24" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "115.239.208.0/20" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.239.224.0/21" # AS58461, CT-HangZhou-IDC, CN, hosting
    "115.239.248.0/21" # AS58461, CT-HangZhou-IDC, CN, hosting
    "116.1.236.0/22" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting (and 1 more)
    "116.8.104.0/22" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "116.8.108.0/23" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "116.8.116.0/22" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting (and 1 more)
    "116.8.130.0/23" # AS138991, CHINATELECOM-GUANGXI-LIUZHOU-IDC, CN, hosting
    "116.8.132.0/23" # AS138991, CHINATELECOM-GUANGXI-LIUZHOU-IDC, CN, hosting
    "116.10.125.0/24" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.10.184.0/21" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.11.120.0/21" # AS138991, CHINATELECOM-GUANGXI-LIUZHOU-IDC, CN, hosting
    "116.11.248.0/24" # AS138991, CHINATELECOM-GUANGXI-LIUZHOU-IDC, CN, hosting
    "116.11.252.0/22" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.19.50.0/23" # AS135089, CHINANET-Guangzhou-Southbase-IDC, CN, hosting
    "116.19.151.0/24" # AS135089, CHINANET-Guangzhou-Southbase-IDC, CN, hosting
    "116.31.70.0/24" # AS135089, CHINANET-Guangzhou-Southbase-IDC, CN, hosting
    "116.53.36.0/22" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "116.55.221.0/24" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "116.55.222.0/24" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "116.55.225.0/24" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.55.226.0/23" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.55.228.0/22" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.55.232.0/21" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.55.240.0/22" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.55.245.0/24" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.55.246.0/23" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.55.248.0/21" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "116.62.0.0/16" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "116.63.64.0/19" # AS58466, CHINANET Guangdong province network, CN, hosting
    "116.63.128.0/18" # AS58519, Cloud Computing Corporation, CN, hosting
    "116.128.128.0/20" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.144.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.148.0/24" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.150.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.152.0/21" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.160.0/20" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.176.0/21" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.184.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.128.188.0/24" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "116.129.224.0/24" # AS10206, CUZW-CN, CN, hosting
    "116.129.226.0/24" # AS10206, CUZW-CN, CN, hosting
    "116.129.242.0/23" # AS10206, CUZW-CN, CN, hosting
    "116.130.23.0/24" # AS152120, UNICOM-TJGC-IDC, CN, hosting
    "116.130.24.0/23" # AS152120, UNICOM-TJGC-IDC, CN, hosting
    "116.135.224.0/19" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "116.136.152.0/22" # AS139007, UNICOM InnerMongolia province network, CN, hosting
    "116.147.0.0/22" # AS140716, UNICOM JiangSu WuXi IDC network, CN, hosting
    "116.147.4.0/23" # AS140716, UNICOM JiangSu WuXi IDC network, CN, hosting
    "116.147.10.0/23" # AS140716, UNICOM JiangSu WuXi IDC network, CN, hosting
    "116.147.12.0/23" # AS140716, UNICOM JiangSu WuXi IDC network, CN, hosting
    "116.147.36.0/22" # AS140716, UNICOM JiangSu WuXi IDC network, CN, hosting
    "116.172.64.0/19" # AS140707, UNICOM Ningxia province network, CN, hosting
    "116.172.96.0/21" # AS140707, UNICOM Ningxia province network, CN, hosting
    "116.182.0.0/16" # AS137539, UNICOM-Harbin-IDC, CN, hosting
    "116.196.0.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.196.8.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.196.12.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.196.64.0/18" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.196.176.0/21" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "116.196.218.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.196.220.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.197.148.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "116.197.150.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "116.198.0.0/18" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.198.64.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.198.72.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.198.96.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "116.198.192.0/18" # AS137699, CHINATELECOM Jiangsu Suqian IDC network, CN, hosting
    "116.199.152.0/22" # AS21859, Zenlayer Inc, US, hosting
    "116.199.158.0/24" # AS21859, Zenlayer Inc, US, hosting
    "116.199.224.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "116.199.232.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "116.199.234.0/24" # AS14618, Amazon.com, Inc, US, cloud
    "116.204.0.0/17" # AS55990, Huawei Cloud Service data center, CN, cloud
    "116.205.0.0/16" # AS55990, Huawei Cloud Service data center, CN, cloud
    "116.206.72.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "116.207.98.0/23" # AS136191, CHINATELECOM-HUBEI-YICHANG-IDC, CN, hosting
    "116.207.128.0/18" # AS136191, CHINATELECOM-HUBEI-YICHANG-IDC, CN, hosting
    "116.211.68.0/22" # AS58563, CHINANET Hubei province network, CN, hosting
    "116.211.72.0/21" # AS58563, CHINANET Hubei province network, CN, hosting
    "116.211.80.0/20" # AS58563, CHINANET Hubei province network, CN, hosting
    "116.211.96.0/19" # AS58563, CHINANET Hubei province network, CN, hosting
    "116.211.128.0/17" # AS58563, CHINANET Hubei province network, CN, hosting
    "116.214.100.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "116.214.120.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "116.218.0.0/18" # AS55990, Huawei Cloud Service data center, CN, cloud
    "116.218.64.0/19" # AS55990, Huawei Cloud Service data center, CN, cloud
    "116.218.128.0/20" # AS55990, Huawei Cloud Service data center, CN, cloud
    "116.218.144.0/21" # AS55990, Huawei Cloud Service data center, CN, cloud
    "116.251.64.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "116.252.178.0/23" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.252.180.0/23" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.252.183.0/24" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.252.184.0/24" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.252.187.0/24" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.253.24.0/21" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "116.253.56.0/21" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "116.253.189.0/24" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.253.190.0/23" # AS138169, ASEAN-INTERNATIONAL-INFORMATION-GARDEN-IDC, CN, hosting
    "116.253.208.0/21" # AS137693, CHINATELECOM-Guangxi-Nanning-IDC, CN, hosting
    "117.55.205.0/24" # AS21859, Zenlayer Inc, US, hosting
    "117.179.0.0/16" # AS132525, HeiLongJiang Mobile Communication Company Limited, CN, mobile
    "117.181.0.0/16" # AS9808, China Mobile Communications Group Co., Ltd, CN, mobile
    "117.182.0.0/16" # AS9808, China Mobile Communications Group Co., Ltd, CN, mobile
    "117.183.0.0/16" # AS9808, China Mobile Communications Group Co., Ltd, CN, mobile
    "117.8.188.0/24" # AS152120, UNICOM-TJGC-IDC, CN, hosting
    "117.18.100.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "117.21.56.0/21" # AS149837, ChinaNet-JX-Yunhe-IDC, CN, hosting
    "117.21.178.0/23" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "117.21.180.0/22" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "117.21.184.0/22" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "117.21.188.0/23" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "117.21.216.0/22" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "117.21.232.0/22" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "117.21.238.0/23" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "117.21.243.0/24" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "117.21.246.0/23" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "117.21.248.0/22" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "117.21.252.0/23" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "117.23.2.0/24" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "117.23.56.0/24" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "117.23.58.0/24" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "117.24.0.0/20" # AS133776, CHINATELECOM-Fujian-Quanzhou-IDC1, CN, hosting
    "117.24.160.0/20" # AS58772, CHINANET Fujian province Fuzhou IDC network, CN, hosting
    "117.24.240.0/20" # AS133776, CHINATELECOM-Fujian-Quanzhou-IDC1, CN, hosting
    "117.27.132.0/23" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.135.0/24" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.136.0/21" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.144.0/20" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.224.0/20" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.240.0/21" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.248.0/22" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.253.0/24" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.27.254.0/23" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "117.32.233.0/24" # AS4835, CHINANET-IDC-SN, CN, hosting
    "117.33.128.0/18" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "117.33.224.0/19" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "117.34.0.0/17" # AS4835, CHINANET-IDC-SN, CN, hosting (and 1 more)
    "117.34.208.0/21" # AS134768, CHINANET SHAANXI province Cloud Base network, CN, hosting
    "117.40.144.0/21" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "117.41.160.0/19" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "117.41.224.0/19" # AS134238, CHINANET Jiangx province IDC network, CN, hosting
    "117.48.32.0/19" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.48.64.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.48.80.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.48.88.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.48.100.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.48.104.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.48.112.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.48.156.0/23" # AS140717, UNICOM JiangSu Suzhou IDC network, CN, hosting
    "117.48.192.0/24" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.195.0/24" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.196.0/22" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.200.0/21" # AS58466, CHINANET Guangdong province network, CN, hosting (and 1 more)
    "117.48.216.0/23" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.218.0/24" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.220.0/22" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.224.0/21" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.232.0/23" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.234.0/24" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.48.236.0/22" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.50.0.0/16" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.51.160.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "117.51.168.0/21" # AS58466, CHINANET Guangdong province network, CN, hosting
    "117.55.205.0/24" # AS21859, Zenlayer Inc, US, hosting
    "117.60.114.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "117.60.124.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "117.62.200.0/21" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting
    "117.62.216.0/21" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting
    "117.62.232.0/21" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting
    "117.62.240.0/22" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting
    "117.135.194.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.198.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.206.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.209.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.210.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.214.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.216.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.218.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.220.0/22" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.230.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.232.0/22" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.236.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.238.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.240.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.242.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.244.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.246.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.249.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.135.252.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.139.19.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.139.20.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.139.24.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.139.140.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.172.20.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.174.50.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.174.130.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.174.144.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.174.148.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.174.176.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.175.56.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.175.90.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.175.93.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.175.95.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.175.208.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.48.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.56.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.64.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.132.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.216.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.242.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.244.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.248.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.177.251.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "117.187.7.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.21.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.22.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.24.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.38.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.40.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.46.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.51.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.112.0/21" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.128.0/20" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.144.0/22" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.148.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.150.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.178.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.180.0/22" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.184.0/21" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.201.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.202.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.204.0/22" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.208.0/21" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.216.0/22" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.221.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.222.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.240.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.243.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.244.0/22" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.252.0/23" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "117.187.254.0/24" # AS138407, The Internet Data Center of Guizhou Mobile Communication Company Limited, CN, hosting
    "118.26.56.0/22" # AS21859, Zenlayer Inc, US, hosting
    "118.82.7.0/24" # AS21859, Zenlayer Inc, US, hosting
    "118.82.8.0/24" # AS21859, Zenlayer Inc, US, hosting
    "119.8.0.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.18.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.21.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.22.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.24.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.32.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.64.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.192.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.224.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.227.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.228.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.232.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.240.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.248.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.250.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.8.252.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.12.160.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.13.32.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.13.64.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "119.13.160.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "120.230.0.0/16" # AS9808, China Mobile Communications Group Co., Ltd, CN, mobile (and 1 more)
    "121.78.28.0/24" # AS21859, Zenlayer Inc, US, hosting
    "121.91.152.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "121.91.168.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "121.91.200.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "122.8.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "122.10.134.0/23" # AS21859, Zenlayer Inc, US, hosting
    "122.10.138.0/23" # AS21859, Zenlayer Inc, US, hosting
    "122.10.140.0/22" # AS21859, Zenlayer Inc, US, hosting
    "122.10.144.0/22" # AS21859, Zenlayer Inc, US, hosting
    "122.10.149.0/24" # AS21859, Zenlayer Inc, US, hosting
    "122.10.152.0/21" # AS21859, Zenlayer Inc, US, hosting
    "122.10.160.0/22" # AS21859, Zenlayer Inc, US, hosting (and 2 more)
    "122.10.196.0/22" # AS21859, Zenlayer Inc, US, hosting
    "122.10.220.0/22" # AS21859, Zenlayer Inc, US, hosting
    "122.10.224.0/22" # AS21859, Zenlayer Inc, US, hosting
    "122.10.244.0/22" # AS21859, Zenlayer Inc, US, hosting
    "122.10.251.0/24" # AS21859, Zenlayer Inc, US, hosting
    "122.10.253.0/24" # AS21859, Zenlayer Inc, US, hosting
    "122.10.255.0/24" # AS21859, Zenlayer Inc, US, hosting
    "122.50.14.0/24" # AS21859, Zenlayer Inc, US, hosting
    "124.71.248.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "124.71.250.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "124.71.252.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "124.81.0.0/16" # AS136907, HUAWEI CLOUDS, HK, cloud
    "124.158.115.0/24" # AS55821, RADIUS TELECOMS, INC, PH, isp
    "124.243.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "128.1.0.0/16" # AS21859, Zenlayer Inc, US, hosting (and 9 more)
    "128.14.0.0/16" # AS21859, Zenlayer Inc, US, hosting (and 7 more)
    "129.134.0.0/16" # AS32934, Facebook, Inc, US, company (and 3 more)
    "129.227.0.0/18" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "129.227.64.0/19" # AS21859, Zenlayer Inc, US, hosting
    "129.227.96.0/23" # AS21859, Zenlayer Inc, US, hosting
    "129.227.99.0/24" # AS21859, Zenlayer Inc, US, hosting
    "129.227.102.0/23" # AS150436, Byteplus Pte. Ltd, SG, cloud (and 1 more)
    "129.227.104.0/21" # AS21859, Zenlayer Inc, US, hosting
    "129.227.112.0/20" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "129.227.128.0/17" # AS21859, Zenlayer Inc, US, hosting (and 7 more)
    "131.0.28.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "131.255.20.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "132.196.82.48/28" # AS8075, Microsoft Corporation, US, cloud
    "132.196.86.0/24" # AS8075, Microsoft Corporation, US, cloud
    "135.119.134.128/28" # AS8075, Microsoft Corporation, US, cloud
    "135.119.134.192/28" # AS8075, Microsoft Corporation, US, cloud
    "135.220.73.208/28" # AS8075, Microsoft Corporation, US, cloud
    "135.220.73.240/28" # AS8075, Microsoft Corporation, US, cloud
    "135.234.64.0/24" # AS8075, Microsoft Corporation, US, cloud
    "135.237.131.208/28" # AS8075, Microsoft Corporation, US, cloud
    "135.237.133.48/28" # AS8075, Microsoft Corporation, US, cloud
    "135.237.133.112/28" # AS8075, Microsoft Corporation, US, cloud
    "136.0.251.0/24" # AS397032, SPARKED HOST LLC, US, hosting
    "137.135.183.96/28" # AS8075, Microsoft Corporation, US, cloud
    "137.135.190.240/28" # AS8075, Microsoft Corporation, US, cloud
    "137.135.191.32/28" # AS8075, Microsoft Corporation, US, cloud
    "137.135.191.176/28" # AS8075, Microsoft Corporation, US, cloud
    "138.59.120.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "138.91.30.48/28" # AS8075, Microsoft Corporation, US, cloud
    "138.91.46.96/28" # AS8075, Microsoft Corporation, US, cloud
    "138.117.220.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "138.185.96.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "138.204.136.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "138.255.144.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "139.9.98.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "139.95.0.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.16.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.22.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.24.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.32.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.40.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.64.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.96.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.128.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.144.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "139.95.192.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "140.150.9.0/24" # AS54994, Meteverse Limited, CA, hosting
    "140.150.17.0/24" # AS21859, Zenlayer Inc, US, hosting
    "140.205.1.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "140.205.122.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "141.140.29.0/24" # AS21859, Zenlayer Inc, US, hosting
    "143.14.125.0/24" # AS21859, Zenlayer Inc, US, hosting
    "143.109.61.0/24" # AS21859, Zenlayer Inc, US, hosting
    "144.31.42.0/24" # AS21859, Zenlayer Inc, US, hosting
    "144.31.44.0/24" # AS21859, Zenlayer Inc, US, hosting
    "144.225.88.0/24" # AS21859, Zenlayer Inc, US, hosting
    "146.103.69.0/24" # AS54994, Meteverse Limited, CA, hosting
    "146.174.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "147.75.208.0/20" # not routed
    "147.90.200.0/24" # AS21859, Zenlayer Inc, US, hosting
    "147.139.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "148.135.196.0/23" # AS21859, Zenlayer Inc, US, hosting
    "148.135.204.0/23" # AS21859, Zenlayer Inc, US, hosting
    "148.145.128.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "148.145.160.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "148.145.192.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "148.145.224.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "148.145.240.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "148.145.252.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "149.129.0.0/20" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "149.129.16.0/21" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "149.129.32.0/19" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "149.129.64.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "149.129.128.0/17" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "149.232.128.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "150.40.128.0/17" # AS136907, HUAWEI CLOUDS, HK, cloud
    "150.241.131.0/24" # AS21859, Zenlayer Inc, US, hosting
    "151.240.28.0/24" # AS21859, Zenlayer Inc, US, hosting
    "151.242.87.0/24" # AS21859, Zenlayer Inc, US, hosting
    "151.243.101.0/24" # AS21859, Zenlayer Inc, US, hosting
    "151.244.188.0/24" # AS21859, Zenlayer Inc, US, hosting
    "153.43.44.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.28.158.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.41.82.0/23" # AS21859, Zenlayer Inc, US, hosting
    "154.41.84.0/23" # AS21859, Zenlayer Inc, US, hosting
    "154.46.26.0/23" # AS21859, Zenlayer Inc, US, hosting
    "154.48.243.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.48.249.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.48.255.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.51.247.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.56.112.0/23" # AS21859, Zenlayer Inc, US, hosting
    "154.73.232.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.81.16.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "154.81.152.0/22" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "154.86.32.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "154.89.5.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.93.2.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.194.56.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.196.152.0/21" # AS153671, Liasail Global Hongkong Limited, HK, hosting (and 1 more)
    "154.196.170.0/23" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "154.196.248.0/22" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "154.197.45.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.201.1.0/24" # AS21859, Zenlayer Inc, US, hosting
    "154.220.192.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "156.59.0.0/18" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "156.59.64.0/21" # AS21859, Zenlayer Inc, US, hosting
    "156.59.72.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.74.0/23" # AS21859, Zenlayer Inc, US, hosting
    "156.59.76.0/22" # AS21859, Zenlayer Inc, US, hosting
    "156.59.80.0/21" # AS21859, Zenlayer Inc, US, hosting
    "156.59.88.0/22" # AS21859, Zenlayer Inc, US, hosting
    "156.59.92.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.94.0/23" # AS21859, Zenlayer Inc, US, hosting
    "156.59.96.0/21" # AS21859, Zenlayer Inc, US, hosting
    "156.59.104.0/22" # AS21859, Zenlayer Inc, US, hosting
    "156.59.108.0/23" # AS24429, Zhejiang Taobao Network Co.,Ltd, CN, company (and 1 more)
    "156.59.111.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.112.0/21" # AS21859, Zenlayer Inc, US, hosting
    "156.59.120.0/23" # AS21859, Zenlayer Inc, US, hosting
    "156.59.123.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.124.0/22" # AS21859, Zenlayer Inc, US, hosting
    "156.59.128.0/18" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "156.59.192.0/21" # AS21859, Zenlayer Inc, US, hosting
    "156.59.200.0/23" # AS21859, Zenlayer Inc, US, hosting
    "156.59.207.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.208.0/22" # AS21859, Zenlayer Inc, US, hosting
    "156.59.212.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.215.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.216.0/23" # AS63593, HeyTap PTE.LTD, CN, company (and 1 more)
    "156.59.221.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.222.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.59.224.0/19" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "156.226.0.0/23" # AS21859, Zenlayer Inc, US, hosting
    "156.229.120.0/23" # AS21859, Zenlayer Inc, US, hosting
    "156.230.32.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "156.230.64.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "156.231.70.0/23" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.231.88.0/21" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.232.16.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "156.238.12.0/23" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.238.28.0/22" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.238.60.0/22" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.239.244.0/23" # AS21859, Zenlayer Inc, US, hosting
    "156.240.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "156.241.129.0/24" # AS17561, LARUS Limited, HK, hosting
    "156.241.133.0/24" # AS17561, LARUS Limited, HK, hosting
    "156.241.135.0/24" # AS17561, LARUS Limited, HK, hosting
    "156.242.64.0/23" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.242.100.0/22" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.242.104.0/22" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "156.252.29.0/24" # AS21859, Zenlayer Inc, US, hosting
    "156.253.16.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "157.119.23.0/24" # AS21859, Zenlayer Inc, US, hosting
    "157.240.0.0/16" # AS32934, Facebook, Inc, US, company (and 10 more)
    "158.173.78.0/24" # AS21859, Zenlayer Inc, US, hosting
    "159.138.0.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.64.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.76.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.80.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.96.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.128.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.160.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.176.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.188.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.192.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.208.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.216.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.220.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "159.138.224.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "160.202.44.0/24" # AS153671, Liasail Global Hongkong Limited, HK, hosting
    "161.117.0.0/16" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "162.128.16.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.20.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.32.0/21" # AS21859, Zenlayer Inc, US, hosting
    "162.128.40.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.43.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.44.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.46.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.48.0/20" # AS21859, Zenlayer Inc, US, hosting
    "162.128.67.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.96.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.100.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.102.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.105.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.107.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.109.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.110.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.114.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.116.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.118.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.128.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.133.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.136.0/21" # AS21859, Zenlayer Inc, US, hosting
    "162.128.144.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.147.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.148.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.152.0/21" # AS21859, Zenlayer Inc, US, hosting
    "162.128.160.0/20" # AS21859, Zenlayer Inc, US, hosting
    "162.128.176.0/21" # AS21859, Zenlayer Inc, US, hosting
    "162.128.184.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.188.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.190.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.192.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.194.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.196.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.200.0/21" # AS21859, Zenlayer Inc, US, hosting
    "162.128.208.0/20" # AS21859, Zenlayer Inc, US, hosting
    "162.128.224.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.228.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.232.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.128.236.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.240.0/21" # AS21859, Zenlayer Inc, US, hosting
    "162.128.249.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.250.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.128.252.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.128.254.0/23" # AS21859, Zenlayer Inc, US, hosting
    "162.141.121.0/24" # AS21859, Zenlayer Inc, US, hosting
    "162.221.4.0/22" # AS21859, Zenlayer Inc, US, hosting
    "162.221.192.0/21" # AS21859, Zenlayer Inc, US, hosting
    "163.70.128.0/17" # AS32934, Facebook, Inc, US, company
    "163.77.128.0/17" # AS32934, Facebook, Inc, US, company
    "163.114.128.0/20" # AS54115, Facebook Inc, US, company
    "163.227.179.31/32" # AS397032, SPARKED HOST LLC, US, hosting
    "164.18.240.0/24" # AS21859, Zenlayer Inc, US, hosting
    "166.0.8.0/24" # AS21859, Zenlayer Inc, US, hosting
    "166.0.245.0/24" # AS21859, Zenlayer Inc, US, hosting
    "166.0.246.0/24" # AS21859, Zenlayer Inc, US, hosting
    "166.108.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "168.63.252.240/28" # AS8075, Microsoft Corporation, US, cloud
    "168.93.208.0/24" # AS21859, Zenlayer Inc, US, hosting
    "168.228.200.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "169.40.50.0/24" # AS21859, Zenlayer Inc, US, hosting
    "169.136.122.0/24" # AS21859, Zenlayer Inc, US, hosting
    "169.197.96.0/19" # AS21859, Zenlayer Inc, US, hosting (and 4 more)
    "170.33.20.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "170.33.24.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "170.33.29.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "170.33.30.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "170.33.32.0/22" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.64.0/23" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.66.0/24" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.68.0/23" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.72.0/23" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.76.0/22" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.80.0/22" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.84.0/24" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.88.0/24" # not routed
    "170.33.90.0/24" # not routed
    "170.33.92.0/23" # not routed
    "170.33.104.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "170.33.112.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "170.33.114.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "170.33.129.0/24" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.130.0/23" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.136.0/23" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.33.138.0/24" # AS134963, Alibaba Cloud (Singapore) Private Limited, SG, cloud
    "170.233.48.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "170.238.196.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "172.81.120.0/21" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "172.87.24.0/21" # AS393889, EightJoy Network LLC, US, hosting (and 1 more)
    "172.96.112.0/21" # AS21859, Zenlayer Inc, US, hosting
    "172.96.120.0/23" # AS21859, Zenlayer Inc, US, hosting
    "172.96.125.0/24" # AS21859, Zenlayer Inc, US, hosting
    "172.96.127.0/24" # AS21859, Zenlayer Inc, US, hosting
    "172.178.140.144/28" # AS8075, Microsoft Corporation, US, cloud
    "172.178.141.0/28" # AS8075, Microsoft Corporation, US, cloud
    "172.178.141.112/28" # AS8075, Microsoft Corporation, US, cloud
    "172.178.141.128/28" # AS8075, Microsoft Corporation, US, cloud
    "172.178.141.192/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.193.80/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.193.224/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.194.32/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.194.144/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.195.48/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.202.0/25" # AS8075, Microsoft Corporation, US, cloud
    "172.182.204.0/24" # AS8075, Microsoft Corporation, US, cloud
    "172.182.207.0/25" # AS8075, Microsoft Corporation, US, cloud
    "172.182.209.208/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.211.192/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.213.192/28" # AS8075, Microsoft Corporation, US, cloud
    "172.182.214.0/23" # AS8075, Microsoft Corporation, US, cloud
    "172.182.224.0/28" # AS8075, Microsoft Corporation, US, cloud
    "172.183.143.224/28" # AS8075, Microsoft Corporation, US, cloud
    "172.183.222.128/28" # AS8075, Microsoft Corporation, US, cloud
    "172.203.190.128/28" # AS8075, Microsoft Corporation, US, cloud
    "172.204.16.64/28" # AS8075, Microsoft Corporation, US, cloud
    "172.212.159.64/28" # AS8075, Microsoft Corporation, US, cloud
    "172.213.11.128/27" # AS8075, Microsoft Corporation, US, cloud
    "172.213.12.112/28" # AS8075, Microsoft Corporation, US, cloud
    "172.213.21.0/27" # AS8075, Microsoft Corporation, US, cloud
    "172.213.21.112/28" # AS8075, Microsoft Corporation, US, cloud
    "172.213.21.144/28" # AS8075, Microsoft Corporation, US, cloud
    "172.247.32.0/24" # AS21859, Zenlayer Inc, US, hosting
    "172.247.34.0/23" # AS21859, Zenlayer Inc, US, hosting
    "172.247.38.0/23" # AS21859, Zenlayer Inc, US, hosting
    "173.252.64.0/18" # AS32934, Facebook, Inc, US, company
    "175.29.17.0/24" # AS21859, Zenlayer Inc, US, hosting
    "176.52.128.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "176.56.39.0/24" # AS21859, Zenlayer Inc, US, hosting
    "177.55.192.0/20" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "177.85.48.0/21" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "177.131.160.0/19" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "177.137.32.0/20" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "177.222.160.0/21" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "178.83.18.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.83.58.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.83.100.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.83.199.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.83.222.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.92.11.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.92.20.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.92.24.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.93.178.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.253.228.0/24" # AS21859, Zenlayer Inc, US, hosting
    "178.253.242.0/24" # AS21859, Zenlayer Inc, US, hosting
    "179.60.192.0/22" # AS32934, Facebook, Inc, US, company
    "179.125.128.0/17" # AS28649, Desktop Sigmanet Comunicacao Multimidia SA, BR, isp
    "179.191.192.0/19" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "180.87.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "181.214.100.0/24" # AS21859, Zenlayer Inc, US, hosting
    "181.215.205.0/24" # AS21859, Zenlayer Inc, US, hosting
    "182.160.0.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "182.160.36.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "182.160.43.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "182.160.44.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "182.160.48.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "182.160.52.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "182.160.56.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "182.161.36.0/22" # AS393889, EightJoy Network LLC, US, hosting (and 1 more)
    "183.87.32.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "183.87.64.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "183.87.128.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "185.45.4.0/22" # AS35995, Twitter Inc, US, company
    "185.60.216.0/22" # AS32934, Facebook, Inc, US, company
    "185.89.216.0/22" # AS32934, Facebook, Inc, US, company
    "185.130.5.0/24" # AS21859, Zenlayer Inc, US, hosting
    "185.170.167.0/24" # AS209366, SEMrush CY LTD, CY, crawler
    "185.180.141.0/24" # AS21859, Zenlayer Inc, US, hosting
    "185.191.171.0/24" # AS209366, SEMrush CY LTD, CY, crawler
    "185.193.152.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "185.194.229.0/24" # AS21859, Zenlayer Inc, US, hosting
    "185.194.230.0/24" # AS21859, Zenlayer Inc, US, hosting
    "185.207.112.0/22" # AS21859, Zenlayer Inc, US, hosting
    "185.211.132.0/24" # AS21859, Zenlayer Inc, US, hosting
    "185.213.193.0/24" # AS21859, Zenlayer Inc, US, hosting
    "185.226.196.0/23" # AS21859, Zenlayer Inc, US, hosting
    "186.194.96.0/20" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "186.219.112.0/21" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "186.232.246.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "187.234.192.0/19" # AS8151, UNINET, MX, isp
    "188.64.224.0/21" # AS13414, Twitter Inc, US, company
    "188.119.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "188.132.171.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "188.132.188.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "188.209.140.0/24" # AS21859, Zenlayer Inc, US, hosting
    "188.239.0.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "189.1.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "189.28.96.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "189.113.64.0/20" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "189.127.208.0/20" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "189.233.203.0/24" # AS8151, UNINET, MX, isp
    "189.247.71.0/24" # AS8151, UNINET, MX, isp
    "190.92.192.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "190.98.146.0/24" # AS21859, Zenlayer Inc, US, hosting
    "191.101.148.0/24" # AS21859, Zenlayer Inc, US, hosting
    "191.233.1.128/28" # AS8075, Microsoft Corporation, US, cloud
    "191.233.2.0/28" # AS8075, Microsoft Corporation, US, cloud
    "191.233.194.32/28" # AS8075, Microsoft Corporation, US, cloud
    "191.233.196.112/28" # AS8075, Microsoft Corporation, US, cloud
    "191.233.199.160/28" # AS8075, Microsoft Corporation, US, cloud
    "191.234.167.128/28" # AS8075, Microsoft Corporation, US, cloud
    "191.235.66.16/28" # AS8075, Microsoft Corporation, US, cloud
    "191.235.98.144/28" # AS8075, Microsoft Corporation, US, cloud
    "191.235.99.80/28" # AS8075, Microsoft Corporation, US, cloud
    "191.237.249.64/28" # AS8075, Microsoft Corporation, US, cloud
    "191.239.245.16/28" # AS8075, Microsoft Corporation, US, cloud
    "191.243.88.0/22" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "192.44.68.0/23" # AS63194, Crashlytics, Inc, US, company
    "192.48.236.0/23" # AS63179, Twitter Inc, US, company
    "192.67.236.0/22" # AS23918, NTT Australia Solutions Pty Ltd, AU, transit
    "192.133.76.0/22" # AS13414, Twitter Inc, US, company (and 1 more)
    "192.169.96.0/19" # AS21859, Zenlayer Inc, US, hosting
    "192.210.128.0/17" # AS36352, HostPapa, US, hosting (and 7 more)
    "192.253.210.0/24" # AS21859, Zenlayer Inc, US, hosting
    "192.254.80.0/20" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "193.31.31.40/32" # AS397032, SPARKED HOST LLC, US, hosting
    "193.118.32.0/19" # AS21859, Zenlayer Inc, US, hosting
    "193.118.96.0/19" # AS21859, Zenlayer Inc, US, hosting
    "194.36.35.0/24" # AS21859, Zenlayer Inc, US, hosting
    "194.104.156.0/24" # AS9304, HGC Global Communications Limited, HK, isp
    "194.116.236.215/32" # AS44382, WhiteLabel Fiba Cloud Operation Company, LLC, US, hosting
    "195.58.130.0/24" # AS21859, Zenlayer Inc, US, hosting
    "196.49.68.0/23" # AS328452, DRC - Internet service provider association - DRC, CD, isp
    "196.115.241.193/32" # AS36925, MEDITELECOM, MA, mobile
    "196.177.246.44/32" # AS37693, OOREDOO TUNISIE SA, TN, isp
    "196.191.54.51/32" # AS24757, Ethio Telecom, ET, isp
    "198.11.128.0/18" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "198.12.64.0/18" # AS36352, HostPapa, US, hosting (and 2 more)
    "198.44.164.0/24" # AS62610, Zenlayer Inc, US, hosting
    "198.46.128.0/17" # AS36352, HostPapa, US, hosting (and 5 more)
    "199.16.156.0/22" # AS13414, Twitter Inc, US, company
    "199.59.148.0/22" # AS13414, Twitter Inc, US, company
    "199.91.72.0/22" # AS21859, Zenlayer Inc, US, hosting
    "199.96.56.0/21" # AS13414, Twitter Inc, US, company
    "199.182.233.0/24" # AS21859, Zenlayer Inc, US, hosting
    "199.182.234.0/23" # AS21859, Zenlayer Inc, US, hosting
    "199.182.236.0/23" # AS21859, Zenlayer Inc, US, hosting
    "199.182.238.0/24" # AS21859, Zenlayer Inc, US, hosting
    "199.190.44.0/24" # AS21859, Zenlayer Inc, US, hosting
    "199.190.46.0/23" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "199.201.64.0/22" # AS54115, Facebook Inc, US, company
    "199.241.0.0/21" # AS21859, Zenlayer Inc, US, hosting
    "199.245.56.0/21" # AS21859, Zenlayer Inc, US, hosting
    "201.77.32.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "202.9.114.0/23" # AS23918, NTT Australia Solutions Pty Ltd, AU, transit
    "202.58.107.0/24" # AS21859, Zenlayer Inc, US, hosting
    "202.63.40.0/24" # AS21859, Zenlayer Inc, US, hosting
    "202.76.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "202.144.199.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "202.160.128.0/22" # AS13414, Twitter Inc, US, company
    "202.165.216.0/21" # AS21859, Zenlayer Inc, US, hosting
    "202.170.88.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "202.179.155.0/24" # AS21859, Zenlayer Inc, US, hosting
    "203.54.207.46/32" # AS1221, Telstra Limited, AU, isp
    "203.107.2.0/23" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "203.107.64.0/22" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "203.107.68.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "203.123.80.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "203.167.20.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "203.167.22.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "203.217.0.0/24" # AS21859, Zenlayer Inc, US, hosting
    "204.15.20.0/22" # AS32934, Facebook, Inc, US, company
    "204.80.180.0/24" # not routed
    "204.115.128.0/21" # AS21859, Zenlayer Inc, US, hosting
    "205.186.79.0/24" # AS21859, Zenlayer Inc, US, hosting
    "205.204.96.0/19" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "206.168.173.0/24" # AS397283, SPARKED HOST LLC, US, hosting
    "207.180.52.0/24" # AS21859, Zenlayer Inc, US, hosting
    "208.81.200.0/22" # AS21859, Zenlayer Inc, US, hosting
    "209.97.218.0/24" # AS912, Hut 8 Mining Corp, CA, hosting
    "209.101.27.0/24" # AS21859, Zenlayer Inc, US, hosting
    "209.101.51.0/24" # AS21859, Zenlayer Inc, US, hosting
    "209.101.60.0/24" # AS21859, Zenlayer Inc, US, hosting
    "209.177.80.0/20" # AS21859, Zenlayer Inc, US, hosting
    "209.237.192.0/19" # AS63179, Twitter Inc, US, company
    "210.61.104.0/24" # AS21859, Zenlayer Inc, US, hosting
    "210.87.206.0/24" # AS135120, PROJECT ELIV, KR, hosting
    "211.56.131.0/24" # AS21859, Zenlayer Inc, US, hosting
    "211.56.132.0/23" # AS21859, Zenlayer Inc, US, hosting
    "211.56.134.0/24" # AS21859, Zenlayer Inc, US, hosting
    "211.79.102.0/24" # AS7536, chiaochiao ltd, TW, hosting
    "212.34.192.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "212.135.30.0/24" # AS21859, Zenlayer Inc, US, hosting
    "212.192.28.198/32" # AS397032, SPARKED HOST LLC, US, hosting
    "213.139.235.0/24" # AS21859, Zenlayer Inc, US, hosting
    "213.250.128.0/18" # AS136907, HUAWEI CLOUDS, HK, cloud
    "216.9.224.0/22" # AS44382, WhiteLabel Fiba Cloud Operation Company, LLC, US, hosting
    "216.73.208.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "216.73.216.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "216.132.101.0/24" # AS21859, Zenlayer Inc, US, hosting
    "216.195.216.0/22" # AS21859, Zenlayer Inc, US, hosting
    "216.247.99.0/24" # AS21859, Zenlayer Inc, US, hosting
    "217.113.196.0/24" # AS218653, BABBAR SAS, FR, crawler
    "217.198.191.0/24" # AS21859, Zenlayer Inc, US, hosting
    "219.83.0.0/19" # AS136907, HUAWEI CLOUDS, HK, cloud
    "219.83.32.0/20" # AS136907, HUAWEI CLOUDS, HK, cloud
    "219.83.76.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "219.83.80.0/21" # AS136907, HUAWEI CLOUDS, HK, cloud
    "219.83.112.0/22" # AS136907, HUAWEI CLOUDS, HK, cloud
    "219.83.121.0/24" # AS136907, HUAWEI CLOUDS, HK, cloud
    "219.83.122.0/23" # AS136907, HUAWEI CLOUDS, HK, cloud
    "207.2.117.0/24" # AS14618, Amazon.com, Inc, US, cloud
    "207.8.192.0/19" # AS16509, Amazon.com, Inc, US, cloud
    "207.8.224.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.8.248.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "207.9.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.200.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.204.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.206.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.209.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.211.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.212.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.216.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.222.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.224.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.232.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.236.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.238.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.240.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.245.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.246.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.21.248.0/21" # AS16509, Amazon.com, Inc, US, cloud
    "207.34.10.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.36.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "207.45.79.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.46.0.0/19" # AS8075, Microsoft Corporation, US, cloud
    "207.46.36.0/22" # AS8075, Microsoft Corporation, US, cloud
    "207.46.40.0/21" # AS8075, Microsoft Corporation, US, cloud
    "207.46.48.0/20" # AS8075, Microsoft Corporation, US, cloud
    "207.46.64.0/18" # AS8075, Microsoft Corporation, US, cloud
    "207.46.128.0/17" # AS8075, Microsoft Corporation, US, cloud
    "207.66.104.0/22" # AS14618, Amazon.com, Inc, US, cloud (and 1 more)
    "207.66.108.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.68.128.0/18" # AS8075, Microsoft Corporation, US, cloud
    "207.90.252.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.93.112.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.94.0.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.94.32.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.94.64.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.94.128.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.94.160.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.94.208.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.103.0.0/16" # AS8075, Microsoft Corporation, US, cloud
    "207.110.136.0/22" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "207.127.128.0/17" # AS16509, Amazon.com, Inc, US, cloud
    "207.154.144.0/22" # AS396982, Google LLC, US, cloud
    "207.166.160.0/19" # AS150436, Byteplus Pte. Ltd, SG, cloud
    "207.167.92.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.167.126.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.171.160.0/19" # AS16509, Amazon.com, Inc, US, cloud
    "207.174.51.0/24" # AS8075, Microsoft Corporation, US, cloud
    "207.174.61.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.175.0.0/16" # AS396982, Google LLC, US, cloud
    "207.176.254.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.180.10.0/24" # AS8075, Microsoft Corporation, US, cloud
    "207.180.22.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.180.27.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.180.33.0/24" # AS396982, Google LLC, US, cloud
    "207.180.52.0/24" # AS21859, Zenlayer Inc, US, hosting
    "207.186.198.0/23" # AS14618, Amazon.com, Inc, US, cloud
    "207.186.206.0/23" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "207.188.16.0/24" # AS8075, Microsoft Corporation, US, cloud
    "207.189.184.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.202.16.0/22" # AS14618, Amazon.com, Inc, US, cloud (and 1 more)
    "207.202.20.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.202.22.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.202.28.0/22" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "207.202.32.0/22" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "207.202.36.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.202.64.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "207.202.80.0/22" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "207.202.128.0/17" # AS16509, Amazon.com, Inc, US, cloud
    "207.207.64.0/19" # AS16509, Amazon.com, Inc, US, cloud
    "207.207.176.0/22" # AS16509, Amazon.com, Inc, US, cloud
    "207.207.186.0/23" # AS14618, Amazon.com, Inc, US, cloud
    "207.207.188.0/22" # AS16509, Amazon.com, Inc, US, cloud (and 1 more)
    "207.207.210.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.210.115.0/24" # AS14618, Amazon.com, Inc, US, cloud
    "207.210.187.0/24" # AS8075, Microsoft Corporation, US, cloud
    "207.211.192.0/20" # AS14618, Amazon.com, Inc, US, cloud
    "207.217.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "207.221.0.0/19" # AS16509, Amazon.com, Inc, US, cloud
    "207.223.80.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.223.128.0/19" # AS16509, Amazon.com, Inc, US, cloud
    "207.223.160.0/20" # AS15169, Google LLC, US, cloud
    "207.223.192.0/19" # AS16509, Amazon.com, Inc, US, cloud
    "207.223.224.0/20" # AS16509, Amazon.com, Inc, US, cloud
    "207.230.112.0/24" # AS9009, M247 Europe SRL, RO, hosting
    "207.230.115.0/24" # AS9009, M247 Europe SRL, RO, hosting
    "207.230.117.0/24" # AS9009, M247 Europe SRL, RO, hosting
    "207.230.118.0/23" # AS9009, M247 Europe SRL, RO, hosting
    "207.230.120.0/23" # AS9009, M247 Europe SRL, RO, hosting
    "207.230.124.0/24" # AS9009, M247 Europe SRL, RO, hosting
    "207.230.126.0/24" # AS9009, M247 Europe SRL, RO, hosting
    "207.230.136.0/24" # AS14618, Amazon.com, Inc, US, cloud
    "207.230.140.0/22" # AS14618, Amazon.com, Inc, US, cloud
    "207.230.144.0/24" # AS14618, Amazon.com, Inc, US, cloud
    "207.230.151.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.230.156.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.230.158.0/24" # AS14618, Amazon.com, Inc, US, cloud
    "207.234.128.0/17" # AS16509, Amazon.com, Inc, US, cloud
    "207.240.0.0/16" # AS16509, Amazon.com, Inc, US, cloud
    "207.241.146.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "207.241.195.0/24" # AS8075, Microsoft Corporation, US, cloud
    "207.244.197.0/24" # AS14618, Amazon.com, Inc, US, cloud
    "220.36.0.0/15" # AS16509, Amazon.com, Inc, US, cloud
    "220.154.0.0/20" # AS141679, CHINATELECOM-IDC-BTHBD-AP, CN, hosting (and 1 more)
    "220.154.16.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting (and 1 more)
    "220.154.64.0/20" # AS135089, CHINANET-Guangzhou-Southbase-IDC, CN, hosting
    "220.154.80.0/22" # AS135089, CHINANET-Guangzhou-Southbase-IDC, CN, hosting
    "220.154.116.0/23" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "220.154.128.0/20" # AS134756, CHINANET Nanjing Jishan IDC network, CN, hosting (and 1 more)
    "220.154.147.0/24" # AS146966, CHINANET-YANGZHOUNORTH-IDC, CN, hosting
    "220.157.65.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "220.157.66.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "220.157.68.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "220.157.72.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "220.157.76.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "220.157.78.0/24" # AS16509, Amazon.com, Inc, US, cloud
    "220.157.88.0/23" # AS16509, Amazon.com, Inc, US, cloud
    "220.160.32.0/20" # AS133776, CHINATELECOM-Fujian-Quanzhou-IDC1, CN, hosting
    "220.162.237.0/24" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "220.162.238.0/23" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "220.162.240.0/24" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "220.162.242.0/24" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "220.162.244.0/24" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "220.162.246.0/23" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "220.162.248.0/21" # AS133774, CHINATELECOM-FUJIAN-FUZHOU-IDC1, CN, hosting
    "220.163.254.0/24" # AS134766, CHINANET Yunnan province IDC2 network, CN, hosting
    "220.165.0.0/22" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "220.165.4.0/23" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "220.165.7.0/24" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "220.165.8.0/21" # AS134765, CHINANET Yunnan province IDC1 network, CN, hosting
    "220.166.63.0/24" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.166.104.0/24" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.166.180.0/24" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.5.0/24" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.6.0/23" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.8.0/23" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.100.0/22" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.104.0/22" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.108.0/23" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.110.0/24" # AS38283, CHINANET SiChuan Telecom Internet Data Center, CN, hosting
    "220.167.142.0/23" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "220.167.180.0/23" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "220.167.182.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "220.170.91.0/24" # AS63838, CT-HuNan-Hengyang-IDC, CN, hosting
    "220.170.112.0/24" # AS63838, CT-HuNan-Hengyang-IDC, CN, hosting
    "220.177.22.0/24" # AS139201, Jiangxi Jiujiang IDC, CN, hosting
    "220.181.0.0/17" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.128.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.144.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.148.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.152.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.160.0/20" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.177.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.178.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.180.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.184.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.188.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.181.191.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.185.160.0/19" # AS136190, CHINATELECOM-ZHEJIANG-JINHUA-IDC, CN, hosting
    "220.187.247.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "220.189.221.0/24" # AS136188, CHINATELECOM-ZHEJIANG-NINGBO-IDC, CN, hosting
    "220.189.255.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "220.191.194.0/23" # AS58461, CT-HangZhou-IDC, CN, hosting
    "220.191.199.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "220.191.200.0/24" # AS58461, CT-HangZhou-IDC, CN, hosting
    "220.196.5.0/24" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "220.196.6.0/24" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "220.196.80.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "220.196.128.0/19" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "220.196.160.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "220.196.196.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "220.231.33.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.231.34.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.231.36.0/22" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.231.40.0/21" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.242.180.0/24" # AS23650, AS Number for CHINANET jiangsu province backbone, CN, hosting
    "220.243.153.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.243.154.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.243.156.0/23" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.243.158.0/24" # AS23724, IDC, China Telecommunications Corporation, CN, hosting
    "220.248.42.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "220.249.240.0/21" # AS135061, UNICOM-ShenZhen-IDC, CN, hosting
    "223.5.5.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "223.6.6.0/24" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "223.26.72.0/22" # AS21859, Zenlayer Inc, US, hosting
    "223.149.0.0/16" # AS4134, CHINANET-BACKBONE, CN, isp
    "223.0.1.0/24" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.2.0/24" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.8.0/22" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.12.0/23" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.15.0/24" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.16.0/24" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.30.0/24" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.41.0/24" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.0.126.0/24" # AS63555, Beijing Beilong Yunhai Network Data Technology Corporation, CN, hosting
    "223.4.0.0/14" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud (and 1 more)
    "223.26.72.0/22" # AS21859, Zenlayer Inc, US, hosting
    "223.29.216.0/22" # AS396982, Google LLC, US, cloud
    "223.85.16.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.85.56.0/22" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.85.104.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.85.135.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.86.120.0/21" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.87.0.0/24" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.87.16.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.87.86.0/23" # AS139080, The Internet Data Center of Sichuan Mobile Communication Company Limited, CN, hosting
    "223.166.64.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.166.150.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.166.152.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.166.173.0/24" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.166.222.0/24" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.166.252.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.80.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.104.0/24" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.152.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.156.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.222.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.238.0/23" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.240.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.167.252.0/22" # AS140979, UNICOM-SHFT-IDC, CN, hosting
    "223.221.10.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "223.221.162.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "223.221.177.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "223.221.179.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "223.221.216.0/24" # AS59223, CHINANET Qinghai province IDC network, CN, hosting
    "223.240.64.0/18" # AS140527, CHINANET-ANHUI-WUHU-IDC, CN, hosting
    "223.242.32.0/20" # AS140527, CHINANET-ANHUI-WUHU-IDC, CN, hosting
    "223.244.0.0/18" # AS149178, CT-HEFEI-NANGANG-IDC, CN, hosting
    "223.247.64.0/20" # AS142608, ChinaNet-Anhui-Bengbu-IDC, CN, hosting
    "223.247.96.0/24" # AS134425, CHINANET-HEFEI-QIMENLU-IDC, CN, hosting
    "223.247.102.0/24" # AS134425, CHINANET-HEFEI-QIMENLU-IDC, CN, hosting
    "223.247.112.0/20" # AS132833, CHINANET-ANHUI-WUHU-NEWIDC, CN, hosting
    "223.247.128.0/19" # AS140527, CHINANET-ANHUI-WUHU-IDC, CN, hosting
    "223.247.176.0/20" # AS140527, CHINANET-ANHUI-WUHU-IDC, CN, hosting
    "223.247.192.0/19" # AS140527, CHINANET-ANHUI-WUHU-IDC, CN, hosting
    "223.252.194.0/24" # AS45062, Netease-Network, CN, cloud
    "223.252.199.0/24" # AS45062, Netease-Network, CN, cloud
    "223.252.200.0/23" # AS45062, Netease-Network, CN, cloud
    "223.252.202.0/24" # AS45062, Netease-Network, CN, cloud
    "223.252.205.0/24" # AS45062, Netease-Network, CN, cloud
    "223.252.209.0/24" # AS45062, Netease-Network, CN, cloud
    "223.252.210.0/23" # AS45062, Netease-Network, CN, cloud
    "223.252.212.0/24" # AS45062, Netease-Network, CN, cloud
    "223.252.214.0/23" # AS45062, Netease-Network, CN, cloud
    "223.252.221.0/24" # AS45062, Netease-Network, CN, cloud
    "223.252.222.0/24" # AS45062, Netease-Network, CN, cloud
    "223.255.252.0/23" # AS58519, Cloud Computing Corporation, CN, hosting
    "2001:41d0:303:34e2::1/128" # AS16276, OVH SAS, FR, hosting
    "2001:41d0:303:7c26::1/128" # AS16276, OVH SAS, FR, hosting
    "2001:41d0:303::/48" # AS16276, OVH SAS, FR, hosting
    "2001:448a:2083:1ef0:5cbc:da37:b7d:44/128" # AS7713, PT Telekomunikasi Indonesia, ID, isp
    "2400:3200::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2400:3200:baba::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2400:6680::/32" # AS13414, Twitter Inc, US, company
    "2400:b200:4100::/46" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2401:b180:4100::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2401:db00::/32" # not routed
    "2403:8300:e00::/48" # AS21859, Zenlayer Inc, US, hosting
    "2403:8300:e02::/48" # AS21859, Zenlayer Inc, US, hosting
    "2403:8300:e04::/47" # AS21859, Zenlayer Inc, US, hosting
    "2403:8300:e08::/46" # AS21859, Zenlayer Inc, US, hosting
    "2404:2280:1000::/36" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2404:2280:2000::/35" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2404:2280:4000::/36" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2404:3700::/48" # AS21859, Zenlayer Inc, US, hosting
    "2404:a140:43::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2404:ff40:3000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2405:f080::/39" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:200::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:202::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:400::/39" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:600::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:800::/40" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:a00::/39" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:e02::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:e04::/46" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:e0e::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:e10::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1000::/38" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1400::/46" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1500::/40" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1600::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1602::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1800::/39" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1e02::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1e04::/46" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:1e20::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:2000::/37" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:2800::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:2a00::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:2e00::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:3000::/37" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:4000::/40" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:4100::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:4102::/47" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:4104::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:4200::/39" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2405:f080:ec00::/39" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2408:4000:101::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2408:4000:102::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "2408:4000:1000::/48" # AS37963, Hangzhou Alibaba Advertising Co.,Ltd, CN, cloud
    "2408:4009:500::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4000::/31" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4002::/32" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud (and 1 more)
    "240b:4004::/31" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4006::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4006:1000::/43" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4006:1020::/44" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4007::/32" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4009::/32" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:400b::/32" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:400c::/30" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4010:fffe::/47" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4011::/32" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4012::/48" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4013::/32" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4014::/30" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:4018::/30" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240b:401f::/32" # AS45102, Alibaba (US) Technology Co., Ltd, CN, cloud
    "240d:c010:14b::/48" # AS21859, Zenlayer Inc, US, hosting
    "240d:c010:14c::/48" # AS21859, Zenlayer Inc, US, hosting
    "2600:1700:9f80:3500:c891:abd8:253a:4/128" # AS7018, AT&T Enterprises, LLC, US, isp
    "2602:fa5d::/47" # AS44382, WhiteLabel Fiba Cloud Operation Company, LLC, US, hosting
    "2602:fa87:1::/48" # AS397032, SPARKED HOST LLC, US, hosting
    "2602:fed2:731a::/48" # not routed
    "2602:ffe4::/37" # AS21859, Zenlayer Inc, US, hosting (and 1 more)
    "2602:ffe4:800::/38" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c01::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c02::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c05::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c06::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c09::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c0a::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c0d::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c11::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c13::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c14::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c16::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c18::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c1a::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c1c::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c1f::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c20::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c22::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c26::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c34::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c37::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c3b::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c3c::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c3e::/48" # not routed
    "2602:ffe4:c40::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c42::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c44::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c48::/45" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c50::/46" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c54::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c56::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c58::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c5b::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c5d::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c5e::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c64::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c6c::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c6e::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c70::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c72::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c79::/48" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c7a::/47" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:c9c::/46" # AS21859, Zenlayer Inc, US, hosting
    "2602:ffe4:ca0::/48" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:1000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:2000::/35" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:4000::/35" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:7000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:8000::/34" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:d000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e000::/47" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e002::/48" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e004::/46" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e008::/45" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e010::/48" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e032::/48" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e034::/47" # AS21859, Zenlayer Inc, US, hosting
    "2604:980:e03e::/48" # AS21859, Zenlayer Inc, US, hosting
    "2604:9a00:2010:a0bb:6::/128" # AS30633, Leaseweb USA, Inc, US, hosting
    "2606:1f80::/32" # AS13414, Twitter Inc, US, company
    "2607:a400::/32" # AS21859, Zenlayer Inc, US, hosting
    "2620:0:1c00::/40" # AS32934, Facebook, Inc, US, company
    "2620:10d:c090::/44" # AS54115, Facebook Inc, US, company
    "2801:80:e0::/48" # AS136907, HUAWEI CLOUDS, HK, cloud
    "2803:6080::/29" # not routed
    "2804:1568::/32" # AS263387, PLANET NET, BR, isp
    "2804:4724::/33" # AS267034, OPEN IT SOLUTIONS EIRELI, BR, isp
    "2804:56c::/32" # AS28210, GIGA MAIS FIBRA TELECOMUNICACOES S.A, BR, isp
    "2804:d84::/32" # AS28171, S. O. do Brasil Telecomunicacoes LTDA ME, BR, isp
    "2806:1050:cbff::/48" # AS8151, UNINET, MX, isp
    "2806:1090:cbff::/48" # AS8151, UNINET, MX, isp
    "2806:10a0:cbff::/48" # AS8151, UNINET, MX, isp
    "2a01:f2c0::/29" # AS62610, Zenlayer Inc, US, hosting
    "2a03:2880::/29" # AS32934, Facebook, Inc, US, company (and 6 more)
    "2a03:83e0::/32" # not routed
    "2a04:9d40::/29" # AS13414, Twitter Inc, US, company
    "2a05:2ac0::/29" # AS21859, Zenlayer Inc, US, hosting
    "2a07:db01:5::/48" # AS21859, Zenlayer Inc, US, hosting
    "2a0f:e844:8642::/48" # AS41095, IPTP LTD, GB, transit
    "2a0f:e844:ffff::/48" # not routed
    "2a0f:e846:100::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a0f:e847:2::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a0f:e847:33::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a0f:e847:1312::/48" # AS212504, AdKyNet AdKyNet SAS, FR, hosting
    "2a0f:e8c0::/29" # AS32613, Leaseweb Canada Inc, CA, hosting
    "2a0f:e940::/29" # AS41095, IPTP LTD, GB, transit
    "2a0f:e9c0::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a0f:ea00::/29" # AS41095, IPTP LTD, GB, transit
    "2a0f:ea40::/32" # AS9123, TimeWeb-AS JSC "TIMEWEB", RU, hosting
    "2a0f:ea43:10::/48" # AS41095, IPTP LTD, GB, transit
    "2a0f:ea44:22::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a0f:ea44:33::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a0f:ea44:55::/48" # AS6079, RCN, US, isp
    "2a0f:ea44:8691::/48" # not routed
    "2a0f:ea45::/32" # AS205486, LUAN KLEBER GOMES FARIAS, BR, unknown
    "2a0f:ec00::/29" # AS6079, RCN, US, isp
    "2a0f:fc00::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a10:3040::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a10:30c0::/29" # AS41095, IPTP LTD, GB, transit
    "2a10:3140::/29" # AS12389, PJSC Rostelecom, RU, isp
    "2a10:31c0::/29" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a10:32c0::/29" # AS30633, Leaseweb USA, Inc, US, hosting
    "2a10:3340::/29" # AS214266, ZERODESK LTD, GB, hosting
    "2a10:33c0::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a10:3440::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a10:34c0::/29" # AS19318, Interserver, Inc, US, hosting
    "2a10:35c0::/29" # AS30633, Leaseweb USA, Inc, US, hosting
    "2a10:36c0::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a10:3740::/29" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a10:37c0::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a10:3840::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a10:4a00::/29" # AS214483, FiberPower LLC, US, isp
    "2a10:4e00::/29" # AS6079, RCN, US, isp
    "2a10:5200::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a10:5400::/29" # AS6079, RCN, US, isp
    "2a10:5c00::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a10:6300::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a10:6400::/29" # AS41095, IPTP LTD, GB, transit
    "2a10:6500::/29" # AS6079, RCN, US, isp
    "2a10:6700::/29" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a10:67c2:1::/48" # AS41095, IPTP LTD, GB, transit
    "2a10:67c2:2::/47" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a10:67c2:d6::/48" # AS6079, RCN, US, isp
    "2a10:67c5:2::/48" # AS6079, RCN, US, isp
    "2a10:67c6::/31" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a10:6840::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a10:68c0::/32" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a10:68c5::/32" # AS9123, TimeWeb-AS JSC "TIMEWEB", RU, hosting
    "2a10:68c6::/31" # not routed
    "2a10:6900::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a10:6b00::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a10:6d00::/29" # AS19318, Interserver, Inc, US, hosting
    "2a10:6d40::/29" # AS30633, Leaseweb USA, Inc, US, hosting
    "2a10:6f00::/29" # AS6079, RCN, US, isp
    "2a10:7100::/29" # AS29226, JSC Mastertel, RU, isp
    "2a10:7300::/29" # AS6079, RCN, US, isp
    "2a10:7500::/29" # AS6079, RCN, US, isp
    "2a10:7700::/29" # AS6079, RCN, US, isp
    "2a10:7900::/29" # AS402642, CRLML, US, unknown
    "2a10:7b00::/29" # AS214483, FiberPower LLC, US, isp
    "2a10:7d00::/29" # AS6079, RCN, US, isp
    "2a10:7f00::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a11:1200::/29" # AS6079, RCN, US, isp
    "2a11:1880::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a11:1c40::/29" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a11:3240::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a11:3500::/29" # AS57043, HOSTKEY B.V, NL, hosting
    "2a11:3f80::/29" # AS7029, Windstream Communications LLC, US, isp
    "2a11:4800::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a11:4c40::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a11:4e80::/29" # AS12389, PJSC Rostelecom, RU, isp
    "2a11:5200::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a11:5c80::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a11:6d40::/29" # AS6079, RCN, US, isp
    "2a11:7440::/29" # not routed
    "2a11:7a40::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a11:8700::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a11:8880::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a11:89c0::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a11:90c0::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a11:9340::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a11:9e00::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a11:b200::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a11:b740::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a11:c40::/29" # AS62610, Zenlayer Inc, US, hosting
    "2a11:cb40::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a11:d240::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a11:e580::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a11:efc0::/29" # AS401293, FSTcloud, US, hosting
    "2a11:f040::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a11:fd80::/29" # AS30633, Leaseweb USA, Inc, US, hosting
    "2a12:2c80::/29" # AS6079, RCN, US, isp
    "2a12:3f00::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a12:4ac0::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a12:4b00::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a12:5900::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a12:5e00::/29" # AS25159, PJSC MegaFon, RU, mobile
    "2a12:ac40::/31" # AS30633, Leaseweb USA, Inc, US, hosting
    "2a12:ac43:11::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a12:ac43:acab::/48" # AS41095, IPTP LTD, GB, transit
    "2a12:ac43:baca::/48" # AS16509, Amazon.com, Inc, US, cloud
    "2a12:ac44:8426::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a12:ac44:b5a9::/48" # not routed
    "2a12:ac46:33::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a12:ac46:66::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a12:ac46:77::/48" # AS6079, RCN, US, isp
    "2a12:ac46:99::/48" # AS6079, RCN, US, isp
    "2a12:ba00::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a12:cd00::/29" # AS205544, Leaseweb UK Limited, GB, hosting
    "2a12:d100::/29" # AS12389, PJSC Rostelecom, RU, isp
    "2a12:d540::/29" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a12:d5c0::/29" # AS199925, Phan Nhat Nghi, VG, unknown
    "2a12:d6c0::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a12:da80::/29" # AS62610, Zenlayer Inc, US, hosting
    "2a12:dc00::/29" # AS6079, RCN, US, isp
    "2a12:eb40::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a12:ecc0:11::/48" # AS6079, RCN, US, isp
    "2a12:ecc0:33::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a12:ecc0:44::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a12:ecc0:158::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a12:ecc0:34a::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a12:ecc0:3e2::/48" # AS6079, RCN, US, isp
    "2a12:ecc0:9213::/48" # not routed
    "2a12:ecc0:f8d9::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a12:ecc4:2213::/48" # AS41095, IPTP LTD, GB, transit
    "2a12:ecc5::/32" # AS25159, PJSC MegaFon, RU, mobile
    "2a12:ef00::/29" # AS214266, ZERODESK LTD, GB, hosting
    "2a12:f540::/29" # AS214483, FiberPower LLC, US, isp
    "2a12:f5c0::/29" # AS47152, Fibersix Francesco Ascione trading as FIBERSIX, IT, isp
    "2a13:200::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:540::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:600::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a13:cc0::/29" # AS6079, RCN, US, isp
    "2a13:d40:1::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:d40:2::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:d44::/30" # AS200489, Arkya Networks SAS, FR, unknown
    "2a13:f40::/29" # AS214483, FiberPower LLC, US, isp
    "2a13:1380::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:18c0:1::/48" # AS30633, Leaseweb USA, Inc, US, hosting
    "2a13:18c0:100::/48" # AS25159, PJSC MegaFon, RU, mobile
    "2a13:18c0:200::/48" # AS41095, IPTP LTD, GB, transit
    "2a13:18c5:11::/48" # AS6079, RCN, US, isp
    "2a13:18c6:a::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:18c6:11::/48" # AS212504, AdKyNet AdKyNet SAS, FR, hosting
    "2a13:18c6:99::/48" # AS41095, IPTP LTD, GB, transit
    "2a13:18c6:101::/48" # AS6079, RCN, US, isp
    "2a13:18c6:5584::/48" # not routed
    "2a13:18c6:8512::/48" # AS6079, RCN, US, isp
    "2a13:1940::/29" # AS6079, RCN, US, isp
    "2a13:2b40::/29" # AS19318, Interserver, Inc, US, hosting
    "2a13:2bc0::/29" # AS12389, PJSC Rostelecom, RU, isp
    "2a13:2c40::/29" # AS6079, RCN, US, isp
    "2a13:2cc0::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:2d40::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:2dc0::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:2e40::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:2ec0::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a13:2f40::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a13:2fc0::/29" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:3040::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:3080::/29" # AS6079, RCN, US, isp
    "2a13:3380::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:4900::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:4f00::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a13:5b80::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:5c80::/29" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:7400::/29" # AS41095, IPTP LTD, GB, transit
    "2a13:7900::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:7b00::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a13:7d80::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:8100::/29" # AS6079, RCN, US, isp
    "2a13:8200::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:8c80::/32" # AS34665, Petersburg Internet Network ltd, RU, isp
    "2a13:8c85::/32" # AS207449, Hostinity LEBREUILLY Jeremy trading as Hostinity and as CORENIX, FR, hosting
    "2a13:8c86:22::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a13:8c86:33::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:8c86:44::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:8c86:55::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:8c86:66::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:8c86:88::/48" # AS6079, RCN, US, isp
    "2a13:8c86:10a::/48" # AS6079, RCN, US, isp
    "2a13:8c86:120::/48" # AS207461, host-industry HOSTING INDUSTRY LIMITED, GB, hosting
    "2a13:8c86:140::/48" # AS41095, IPTP LTD, GB, transit
    "2a13:8c86:359::/48" # not routed
    "2a13:8f00::/29" # AS12389, PJSC Rostelecom, RU, isp
    "2a13:9080::/29" # AS19318, Interserver, Inc, US, hosting
    "2a13:9100::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a13:9180::/29" # AS6079, RCN, US, isp
    "2a13:9280::/32" # AS27411, Leaseweb USA, Inc, US, hosting
    "2a13:9281:200::/48" # not routed
    "2a13:9282:100::/48" # AS41095, IPTP LTD, GB, transit
    "2a13:9285:100::/48" # AS6079, RCN, US, isp
    "2a13:9287::/32" # AS9123, TimeWeb-AS JSC "TIMEWEB", RU, hosting
    "2a13:9380::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:9480::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:9680::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:9b00::/29" # AS199925, Phan Nhat Nghi, VG, unknown
    "2a13:9d00::/29" # AS41095, IPTP LTD, GB, transit
    "2a13:9f00::/29" # AS41095, IPTP LTD, GB, transit
    "2a13:a100::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a13:c500::/29" # AS41095, IPTP LTD, GB, transit
    "2a13:c700::/29" # AS197992, DEFSOLUTION LLC, US, hosting
    "2a13:c900:22::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a13:c900:44::/48" # AS30633, Leaseweb USA, Inc, US, hosting
    "2a13:c900:55::/48" # AS41095, IPTP LTD, GB, transit
    "2a13:c900:120::/48" # AS6079, RCN, US, isp
    "2a13:c900:130::/48" # AS200546, Alexandre SAGE trading as VELYS SOFTWARE, FR, hosting
    "2a13:c900:9876::/48" # not routed
    "2a13:c902::/32" # AS214652, Busan-Fibres ANQI CHEN, PW, unknown
    "2a13:c905::/32" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:c906::/31" # not routed
    "2a13:cf00::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:d100::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:d300::/29" # AS214216, HONG KONG NST LABS TECH CO., LIMITED, HK, hosting
    "2a13:d700::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:d900::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:df00::/29" # AS9304, HGC Global Communications Limited, HK, isp
    "2a13:e100:323::/48" # AS6079, RCN, US, isp
    "2a13:e102:1::/48" # AS6079, RCN, US, isp
    "2a13:e102:10::/48" # AS41095, IPTP LTD, GB, transit
    "2a13:e102:d9a1::/48" # not routed
    "2a13:e103::/32" # AS9123, TimeWeb-AS JSC "TIMEWEB", RU, hosting
    "2a13:e104::/32" # not routed
    "2a13:e107:a::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:e107:44::/48" # AS60781, LeaseWeb Netherlands B.V, NL, hosting
    "2a13:f900::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:fa00::/29" # AS132337, ANSPL-AS-AP, SG, unknown
    "2a13:fb00::/29" # AS28753, Leaseweb Deutschland GmbH, DE, hosting
    "2a13:fc00::/29" # AS3257, GTT Communications Inc, US, transit
    "2a13:fd00::/29" # AS41095, IPTP LTD, GB, transit
    "2a0b:21c0:1000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c0:2000::/35" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c0:4000::/34" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c0:8000::/33" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:1000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:3000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:5000::/36" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:6008::/47" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:600a::/48" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:6010::/47" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:6012::/48" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:601b::/48" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:602d::/48" # AS21859, Zenlayer Inc, US, hosting
    "2a0b:21c1:602f::/48" # AS21859, Zenlayer Inc, US, hosting
    "2a10:3c0:3::/48" # AS21859, Zenlayer Inc, US, hosting
    "2a10:3c0:4::/47" # AS21859, Zenlayer Inc, US, hosting
    "2a10:f781:10:cee0::/64" # not routed
    "2a13:9500:aa::/48" # AS21859, Zenlayer Inc, US, hosting
    "2c0f:ef78::/47" # not routed
    "2c0f:ef78:3::/48" # AS63293, Facebook, Inc, US, company
    "2c0f:ef78:5::/48" # AS63293, Facebook, Inc, US, company
    "2c0f:ef78:6::/48" # not routed
    "2c0f:ef78:9::/48" # AS63293, Facebook, Inc, US, company
    "2c0f:ef78:c::/46" # AS63293, Facebook, Inc, US, company
    "2c0f:ef78:10::/47" # AS63293, Facebook, Inc, US, company
    "2c0f:ef78:12::/48" # not routed
    "27.115.0.0/18" # AS17621, CNCGROUP-SH, CN, unknown
    "27.115.64.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "27.115.81.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "27.115.82.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "27.115.84.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "27.115.88.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "27.115.96.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "43.243.148.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "43.250.146.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "43.254.224.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.0.0/17" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.128.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.160.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.162.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.164.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.166.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.168.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.176.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.192.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.200.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.204.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.206.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.208.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.216.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "58.246.224.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.0.0/18" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.64.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.96.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.112.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.116.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.119.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.120.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.128.0/18" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.192.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.200.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.208.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.216.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.224.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.240.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.248.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "58.247.252.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "59.81.64.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "59.81.106.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "103.38.232.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "103.61.190.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "103.108.244.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "103.111.64.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "103.140.14.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "103.144.159.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "103.164.32.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "103.231.16.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "103.234.131.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "103.250.192.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "106.75.224.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.0.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.36.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.40.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.44.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.46.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.48.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.65.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.66.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.68.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.72.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.80.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.96.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.114.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.116.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.120.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.128.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.136.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.140.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.142.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.144.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.160.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.192.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.208.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.212.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.214.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.216.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.224.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.232.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.234.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.238.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.64.240.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.0.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.16.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.20.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.22.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.24.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.32.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.65.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.67.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.68.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.76.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.80.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.88.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.92.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.95.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.96.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.113.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.115.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.119.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.120.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.128.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.160.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.176.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.185.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.186.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.188.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.196.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.200.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.208.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.218.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.221.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.234.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.236.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "112.65.239.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "114.28.248.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "116.66.48.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "116.66.50.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "116.66.53.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "116.128.200.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "116.128.208.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "120.92.186.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "120.136.168.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "120.136.176.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "139.226.0.0/16" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.0.0/17" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.128.0/18" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.192.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.224.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.228.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.230.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.232.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "139.227.240.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.0.0/17" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.128.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.168.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.176.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.192.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.205.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.206.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.210.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.220.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.224.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.233.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.235.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.236.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.239.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.245.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.246.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.206.248.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.0.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.16.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.24.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.29.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.30.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.32.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.48.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.52.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.60.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.74.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.76.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.80.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.96.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.112.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.116.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.132.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.136.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.142.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.144.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.160.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.190.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.192.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.196.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.198.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.200.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.232.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.234.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.236.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.242.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.247.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "140.207.250.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "175.102.20.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "175.102.24.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "182.175.224.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "182.175.240.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "194.138.203.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "202.57.192.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "202.136.218.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "202.136.220.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "202.136.222.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "210.2.1.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.64.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.96.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.112.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.118.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.120.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.128.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.160.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.164.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.166.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.168.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.176.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.220.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.248.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.252.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "210.22.254.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "210.51.35.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "210.51.42.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "210.51.60.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "210.52.213.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "210.52.214.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "210.52.216.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "210.52.222.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.0.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.16.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.20.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.23.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.24.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.33.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.34.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.36.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.40.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.48.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.52.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.56.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.61.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.62.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.64.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.72.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.74.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.77.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.78.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.80.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "211.95.96.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "211.144.192.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "218.96.127.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.0.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.4.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.7.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.8.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.16.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.32.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.40.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.43.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.44.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.46.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.48.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.52.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.54.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.56.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.59.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.60.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.64.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.82.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.84.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.98.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.100.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.104.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.112.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.162.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.176.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.192.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.208.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "220.196.224.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "220.203.224.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.0.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.32.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.40.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.44.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.48.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.56.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.58.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.60.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "220.248.64.0/18" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.0.0/18" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.66.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.68.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.72.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.80.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.96.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.128.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.144.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.148.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.156.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.160.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.168.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.172.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.174.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.176.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.192.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.208.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.216.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.220.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.223.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.224.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.240.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.166.248.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.0.0/18" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.64.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.84.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.86.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.88.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.96.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.105.0/24" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.112.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.128.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.144.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.158.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.160.0/19" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.192.0/20" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.208.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.216.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.220.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.224.0/21" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.232.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.236.0/23" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.244.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "223.167.248.0/22" # AS17621, CNCGROUP-SH, CN, unknown
    "2404:7600:101::/48" # AS17621, CNCGROUP-SH, CN, unknown
    "2405:7040:6001::/48" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9000::/37" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9800::/38" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9c00::/39" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9e00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9f00::/41" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9f80::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9fc0::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9fe0::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9ff0::/45" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9ff8::/46" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9ffc::/48" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8000:9ffe::/48" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8024:8000::/33" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8025::/32" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026::/38" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:400::/41" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:481::/48" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:482::/47" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:484::/46" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:488::/45" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:490::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:4a0::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:4c0::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:500::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:600::/39" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:800::/37" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:1000::/36" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:2000::/35" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:4000::/34" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8026:8000::/33" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:10::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:50::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:80::/41" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:100::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:180::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:1b0::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:200::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:230::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:250::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:260::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:80f1:280::/41" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:820c::/30" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:200::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:d00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:f00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:1a00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:1c00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:2700::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:2900::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:3400::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:3600::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:4e00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:5000::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:5b00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:5d00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:6800::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:6a00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:7500::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:7700::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:8200::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:8400::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:8f00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:9100::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:9c00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:9e00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:a900::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:ab00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:b600::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:b800::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:c300::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:c500::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:d000::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:d200::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:dd00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840c:de00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:200::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:400::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:440::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:600::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:f00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1100::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1140::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1300::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1a00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1a40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1c00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1e00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:1e40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:2000::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:2700::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:2740::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:2900::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:2b00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:2b40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:2d00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:3400::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:3440::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:3600::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:3800::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:3840::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:3a00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:4e00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:4e40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5000::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5200::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5240::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5400::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5b00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5b40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5d00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5f00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:5f40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:6100::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:6800::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:6840::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:6a00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:6c00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:6c40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:6e00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:7500::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:7540::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:7700::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:7900::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:7940::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:7b00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8200::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8240::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8400::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8600::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8640::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8800::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8f00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:8f40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:9100::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:9300::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:9340::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:9500::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:9c00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:9c40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:9e00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:a000::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:a040::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:a200::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:a900::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:a940::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:ab00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:ad00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:ad40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:af00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:b600::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:b640::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:b800::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:ba00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:ba40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:bc00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:c300::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:c340::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:c500::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:c700::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:c740::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:c900::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d000::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d040::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d200::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d400::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d440::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:d600::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:dd00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:dd40::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840d:de00::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840e:dd00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840e:de00::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840f:1e0::/46" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:840f:1e4::/47" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:84e2::/32" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:860c::/30" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:10::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:30::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:40::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:80::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:c0::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:100::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:140::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:170::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:180::/41" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:200::/39" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:400::/38" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:800::/37" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:1000::/36" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:2000::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:2060::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:20e0::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:2100::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:2200::/39" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:2400::/38" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:2800::/37" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:3040::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:3080::/41" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:3100::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:3200::/39" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:3400::/38" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:3800::/37" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4010::/44" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4020::/43" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4040::/42" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4080::/41" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4100::/40" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4200::/39" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4400::/38" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:4800::/37" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:5000::/36" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:6000::/35" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870c:8000::/33" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870d::/32" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:870e::/31" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:880c::/30" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:8810::/31" # AS17621, CNCGROUP-SH, CN, unknown
    "2408:890c::/31" # AS17621, CNCGROUP-SH, CN, unknown
    "45.148.10.0/24" # AS48090, TECHOFF SRV LIMITED, GB, hosting (and 1 more)
    "93.123.109.0/24" # AS48090, TECHOFF SRV LIMITED, GB, hosting
    "195.178.110.0/24" # AS48090, TECHOFF SRV LIMITED, GB, hosting
    "45.198.224.0/24" # AS215925, VPSVAULT.HOST LTD, GB, hosting
    "65.109.20.188/32" # AS24940, Hetzner Online GmbH, DE, hosting
    "37.27.142.228/32" # AS24940, Hetzner Online GmbH, DE, hosting
  ];
}
