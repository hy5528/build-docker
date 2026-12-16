export const ItemTypes = {
  MOVIE: "movie",
  TV: "tv",
  ANA: "ana",
};

// 与 app/globals.css 的 --color-background-light / html.dark 保持一致，
// 供 PWA 标题栏（theme-color）在 Service Worker 预渲染前使用。
export const THEME_COLORS = {
  light: "#f5f4f0",
  dark: "#17191c",
};

export const DEFAULT_VIDEO_SOURCES = [
  {
    id: "1",
    name: "光速",
    key: "gszy",
    url: "https://api.guangsuapi.com/api.php/provide/vod/josn",
    enabled: true,
    type: "video",
  },
  {
    id: "2",
    name: "厂长",
    key: "czzy",
    url: "https://api.changzhang.tv/api.php/provide/vod/",
    enabled: true,
    type: "video",
  },
  {
    id: "3",
    name: "豪华",
    key: "hhzy",
    url: "https://hhzyapi.com/api.php/provide/vod/at/json",
    enabled: true,
    type: "video",
  },
  {
    id: "4",
    name: "量子",
    key: "lzzy",
    url: "https://lzzyapi.com/api.php/provide/vod/from/lzm3u8",
    enabled: true,
    type: "video",
  },
  {
    id: "5",
    name: "聚合",
    key: "7nzy",
    url: "https://vod.7na7.com/",
    enabled: true,
    type: "video",
  },
  {
    id: "6",
    name: "如意",
    key: "rycj",
    url: "https://bycj.rytvapi.com/api.php/provide/vod/from/rym3u8",
    enabled: true,
    type: "video",
  },
  {
    id: "7",
    name: "OK",
    key: "okzy",
    url: "https://api.okzyw.net/api.php/provide/vod",
    enabled: true,
    type: "video",
  },
  {
    id: "8",
    name: "巨量",
    key: "jlzy",
    url: "https://api.juliang.live/api/provide/vod",
    enabled: true,
    type: "video",
  },
  {
    id: "9",
    name: "金鹰",
    key: "jyzy",
    url: "https://jinyingzy.com/api.php/provide/vod",
    enabled: true,
    type: "video",
  },
  {
    id: "10",
    name: "非凡",
    key: "ffzy",
    url: "http://api.ffzyapi.com/api.php/provide/vod/from/ffm3u8",
    enabled: true,
    type: "video",
  },
  {
    id: "11",
    name: "鸭鸭",
    key: "yyzy",
    url: "https://cj.yayazy.net/api.php/provide/vod",
    enabled: true,
    type: "video",
  }
];

// 弹幕默认关闭：不预置任何弹幕源，用户需在设置中显式添加并启用
export const DEFAULT_DANMAKU_SOURCES = [
  {
    id: "dm_paejay",
    name: "公益弹幕源 1 (Paejay)",
    url: "https://paejay-danmu-api.hf.space/87654321",
    enabled: true,
    type: "danmaku",
  },
  {
    id: "dm_xiaosutang",
    name: "公益弹幕源 2 (Xiaosutang)",
    url: "https://xiaosutang-danmu-api.hf.space/87654321",
    enabled: true,
    type: "danmaku",
  },
  {
    id: "dm_handsome923",
    name: "公益弹幕源 3 (Handsome923)",
    url: "https://handsome923-danmu-api.hf.space/87654321",
    enabled: true,
    type: "danmaku",
  },
];
