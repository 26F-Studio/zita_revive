local ins=table.insert

---@class Zict.Entry
---@field word string 每个词条的查询关键词，多个名称用分号分隔，目前访问词条必须完全匹配其中的一个（不过英文字母大小写和空格会被忽略，例如a b c和ABC视为同一个东西）。
---@field title? string 第一行标题
---@field text? string 正文
---@field detail? string 补充内容（用##查询）
---@field link? string 如果有的话会在最后一行显示为“相关链接：xxx.com”

---@type Zict.Entry[]
local utils={
    {
        word="help;帮助;词典;小z词典;zict;zictionary",
        title="Zita-Revive",
        text="欢迎使用《小z词典》！\n本词典收录了大量方块游戏相关词汇和术语，萌新有疑问时发送“#关键词”即可查询\n标题前双井号表示有折叠详情，补发“##”展开\n群管急停 - %stop",
        detail="#推荐/分类/表格  看看目前大家玩的都是哪些游戏\n#新手入门/T旋学习/wiki  常用学习资源\n#社区导航/tool  其他资源",
    },
    {
        word="推荐;游戏推荐",
        text="对战→tetrio、jstris、tec、ppt\n单机→tech、jstris、tetrjs、tec\n偷玩→tetrjs、tech",
    },
    {
        word="分类;游戏分类",
        text=CQ.img(Config.extraData.imgPath.."方块游戏分类.png"),
    },
    {
        word="表格;游戏表格",
        text=CQ.img(Config.extraData.imgPath.."方块游戏表格.png"),
    },
    {
        word="新人;新手;入门;萌新;教程;新手入门;新手教程;入门教程",
        title="新手入门",
        text=CQ.img(Config.extraData.imgPath.."新人引导.png").."注：T-spin等技巧一般需要先完成上述内容，打好基础才能高效理解运用\n另见 #基本哲学",
    },
    {
        word="基本哲学;哲学",
        title="俄罗斯方块的基本哲学",
        text="所有Tetris-like游戏基本都会考验一个共通技能“堆叠能力”：能想象当前块放在各种位置并思考后续几个块的安排\n另外对于竞技向的游戏通常还会考验“操作效率”：想好放哪再操作，并通过 #双旋 和 #极简 等方法减少所需的操作量",
        detail="注：本词条的“俄罗斯方块”指符合 #现代块 词条中的文章的游戏。Tricky Tower、1010等游戏不在此列",
    },
    {
        word="t旋学习;tspin学习",
        title="关于T-Spin学习",
        text="适合开始学T-Spin门槛水平参考：40L达到60s以内（速度够说明堆叠基本功过关）、能够轻松完成全程消四的40L（能稳定平整堆叠）、不使用Hold不降太多速度的前提下比较轻松完成全程消四的40L（有足够的看next的意识和算力）",
        detail="需要指出，要能熟练做出各种T-Spin并不是只看着T-Spin的那一小部分地形就可以玩好的，对玩家堆叠能力和计算next能力同样也有较高的要求。故如果目的主要是提升打块能力、没什么娱乐随便玩玩的成分时，推荐在基础能力没达到上述要求前不用去详细了解具体的T-Spin构造知识，把重点放在前置基本功的练习上就可以了",
    },
    {
        word="wiki;维基;中文wiki;中文维基",
        title="俄罗斯方块中文维基",
        text="俄罗斯方块中文百科全书，由中文玩家建立和维护\n推荐新人有不懂的知识先查阅百科再提问，也欢迎各位玩家作出编辑贡献\n早期大部分条目译自Hard Drop Wiki和Tetris Wiki\n另见 #其他wiki",
        link="tetriswiki.cn 或 t-wiki.cn",
    },
    {
        word="其他wiki;wiki列表;harddrop wiki;tetris wiki;fandom;wiki fandom;tetris wiki fandom",
        title="其他英文wiki",
        text="harddrop.com/wiki（侧重于技巧）\nhttps://tetris.wiki（侧重于收录游戏）\ntetris.fandom.com\n另见 #wiki",
    },
    {
        word="社区;导航;块群;社区导航;社区文档;导航文档;块群文档",
        text="MrZ编写的中国方块社区导航文档，收集了大多数已知的格式形如“俄罗斯方块·[铁🪏壳]”的群",
        link="github.com/MrZ626/modern_tetris_cn_community",
    },
    {
        word="io工具",
        text="另见 #io段位制作 #io塔罗制作 #io玩具制作",
        link="https://mrz626.github.io/random_tio_tools/",
    },
    {
        word="io段位制作;io段位生成",
        text="MrZ制作的TETR.IO段位图制作工具",
        link="https://mrz626.github.io/random_tio_tools/Rank-Studio",
    },
    {
        word="io塔罗制作;io塔罗生成;io塔罗牌制作;io塔罗牌生成",
        text="MrZ制作的QP2塔罗牌制作工具",
        link="https://mrz626.github.io/random_tio_tools/Tarot-Studio",
    },
    {
        word="io玩具制作;io玩具生成",
        text="MrZ制作的QP2圣诞活动玩具制作工具",
        link="https://mrz626.github.io/random_tio_tools/Toy-Studio",
    },
    {
        word="茶站",
        text="teatube.cn",
    },
    {
        word="屁站",
        text="farter.cn",
    },
    {
        word="编号;群编号",
        text="早年QQ还不支持回复和at功能时群内使用的喊人方式（比敲id或者现编外号方便得多），现在在群内比赛等场合也可以作为方便输入的唯一标识符，形成了一种社群文化",
        detail="为了保证不同群的群友自选号时一定不会重复，可以用at功能搜索编号是否已被占用。由于有多个群可以领编号，不同群限定首字母范围（领取后可通用）：研究群是T，Cultris群（已过气）是C，探索群则是其余字母",
        link="github.com/MrZ626/modern_tetris_cn_community/blob/main/qq_group_history.md",
    },
    {
        word="探索组;研究组",
        text="探索组和研究组是 #TSL 比赛的两个组别，性质类似于新人组和专业组\n游戏数据达标或者拿过探索组前几名后就不再能参加探索组了",
    },
    {
        word="群规附录",
        text="#群规附录\n复读：重复发送他人刚发过的雷同消息\n斗图：发送大量图片或表情\n灌水：发送大量无意义的内容\n助力链接：包括各种形式，如拼多多砍一刀、抖音助力等\n无关广告：和方块无关的广告。另如有需要公告宣传，比赛或活动可以找管理，非活动的由群主和管理共同讨论\n卖弱：无上下文或不符合事实的自我贬低、过分谦虚\n误导：在他人认真提问时开误导性的玩笑\n钓鱼：以明知故问的常识问题开始话题\n伸手党：明显能自己解决的问题还来麻烦别人",
    },
    {
        word="键位",
        title="键位设置原则参考",
        text="0.具体的键位并不重要，适合自己的才是最好的\n1.不要让把两个可能需要同时按的键分给一个手指（通常只有几个旋转键不会需要同时按）\n2.不要用不灵活的手指（比如没锻炼过的小指），所有的操作频率都较高",
        detail="*3.根据2021/8的统计，Jstris的40L前一千名中95%的玩家都用右手（惯用手）控制移动\n*4.没必要照抄别人的键位，只需参考前几条就几乎不会对成绩产生影响，可以放心",
    },
    {
        word="手感",
        title="手感",
        text="决定手感因素的有很多，包括设备/程序bug/设计故意/设置不当/姿势不当/新条件不适应/身体疲劳",
        detail="1. 输入延迟受设备配置或者设备状况影响。可以重启/换设备解决；\n2. 程序设计或者优化不好，稳定性差。把设置画面效果拉低可能可以缓解；\n3. 游戏设计故意的。自己适应；\n4. 参数设置设置不当。去改设置；\n5. 游玩姿势姿势不当。不便用力，换个姿势；\n6. 换键位或者换设备后不适应，操作不习惯。多习惯习惯，改改设置；\n7. 肌肉疲劳反应和协调能力下降。睡一觉或者做点体育运动，过段时间（也可能要几天）再来玩",
    },
    {
        word="复读",
        text="？竟然对这个感兴趣吗…\n初始概率0.5%，随消息长度逐渐减小到0%\n每条没复读的消息+0.01%（最多2.6%），每一条其他人的复读临时+6.2%\n每次复读26秒后进入冷静期\n超过62字节和包含坏词的消息视为无效\n包含好词的消息+2.6%\n不会在一轮复读内重复，多次参与的人也不计数",
    },
    {
        word="能量;充能",
        text="查询本词典时返回的字数会消耗能量以防止刷屏，能量会随时间自动恢复（每秒+1）",
    },
    {
        word="tr;glicko;rd",
        text="tetr.io的匹配/排名系统基于glicko，glicko分表示系统对玩家实力的估计，rd表示估计的不确定性\ntr是由所有玩家统计得出的0~25k的规范化数值，S2赛季的中位数是10k",
    },
    -- 其他游戏和软件
    {
        word="宝石;宝石迷阵;bejeweled;bej;bej1;bej2;bej3;bejT;bejeweled1;bejeweled2;bejeweled3;bejeweled twist",
        title="Bejeweled Series",
        text="三消系列神作，类比现代块之于经典块的进步，Bej系列每一作都是前无古人后无来者的“现代三消”，BejT和Bej3的三消玩法至今未被超越",
        link="b23.tv/BV1sE421P7dE  b23.tv/BV1TE421A7wG",
    },
    {
        word="气泡;魔法气泡;噗哟;噗哟噗哟;puyo;puyopuyo",
        text="魔法气泡，一款相同颜色连起来就消除的游戏（有请其他群友解释）",
    },
    {
        word="ZC;Zenith Clicker;点点乐;天穹点点乐;io点点乐",
        text="天穹点点乐，tetr.io中qp2模式的戏仿游戏\nZ酱出品，随时随地爽爬塔！",
        link="github.com/MrZ626/ZenithClicker discord.gg/thqhzSn72j",
    },
    {
        word="similariddle;similarriddle;sr",
        text="Similariddle，一款高难度猜单词游戏，26F Studio参与制作",
        link="store.steampowered.com/app/3408740",
    },
    {
        word="techmino galaxy;galaxy;tg;铁盖;盖勒克西;盖乐克西;盖勒克希;盖乐克希",
        text="在背后默默支撑着整个Techmino续作系列，提供了方块游戏引擎的meta项目",
        detail="并不是做一半才发现项目没有明确规划导致无法继续开发，嗯",
    },
    {
        word="tetrio plus;io plus;tetrio+;io+",
        text="一个tetr.io的插件，提供了自定义皮肤音效等功能，需要手动替换客户端app.asar安装，或火狐浏览器插件商店直装",
    },
    -- 其他常用语
    {
        word="7",
        text="欢迎新人但是方块有7种"..CQ.img(Config.extraData.imgPath.."7.png"),
    },
    {
        word="块;方块;版本",
        text="“俄罗斯方块”并不是一款具体的游戏，而是一个游戏类型，推荐在寻找游戏的时候指定游玩平台、是否接受付费、单人/多人、休闲/专业等条件\n自助查询请发送 #表格",
    },
    {
        word="赞助;打钱",
        text=CQ.img(Config.extraData.imgPath.."pay_z.png"),
    },
    {
        word="赛事赞助;联赛赞助;奖金池",
        text=CQ.img(Config.extraData.imgPath.."pay_flore.png"),
    },
    {
        word="提问;提问的智慧",
        text="提问时请尽量清晰地描述问题，条件不够很难帮到你喵（发送“##”查看示范）",
        detail="例：“[问题现象截图]我使用[设备类型]在[游戏名][版本号]中遇到了[现象]，触发方式是[具体操作]，这是bug吗？是的话如何解决？”\ngist.github.com/burningtnt/360d2b93452560c0413ac1a6e3515642",
    },
    {
        word="tech仓库;techmino仓库;铁壳仓库;铁壳米诺仓库",
        text="github.com/26F-Studio/Techmino\nTechmino的GitHub仓库地址，欢迎Star~",
    },
    {
        word="铁壳ios",
        text="1.下载并打开Filza文件管理器\n2.点击底部收藏夹图标-App管理器，找到Techmino\n3.点击右侧信息图标，点击主程序\n4.打开Techmino.app文件夹（并确认可以在这里编辑）\n5.从Github下载最新的.love游戏包，重命名为game.love并替换刚刚看到的那个，完成",
    },
    {
        word="铁壳mac",
        text=CQ.img(Config.extraData.imgPath.."techmino_mac.jpg"),
    },
    {
        word="zone18;18zone;zone19;19zone",
        text="多练",
    },
    {
        word="zone20;20zone;ultimatris;zone21;21zone;kirbtris",
        text="IRS设置改为typeA然后多刷一刷就行",
    },
    {
        word="zone22;22zone;impossibilitris",
        text=CQ.img(Config.extraData.imgPath.."zone22教程.jpg"),
    },
    {
        word="zone23;23zone;infinitris",
        text=CQ.img(Config.extraData.imgPath.."zone23教程.png"),
    },
    {
        word="跳级;qp2跳级;io跳级",
        text=CQ.img(Config.extraData.imgPath.."io_rank_skip.png"),
    },
    {
        word="临界;qp2临界;io临界",
        text=CQ.img(Config.extraData.imgPath.."io_alt_margin.png"),
    },
    {
        word="tgm1~4",
        text="咋想的，意思是tgm1到tgm4",
    },
    {
        word="ds配色;ds颜色;ds palette;ds调色板",
        text="TechDS_Palette:944,484,569,963,859,984,588",
    },
}
---@type Zict.Entry[]
local main={
    -- 缩写
    {
        word="tsl;方块研究联赛;研究联赛",
        title="俄罗斯方块研究联赛 (Tetris Study League)",
        text="创办于2019年春，是国内历史最久规格最高的现代对战赛事，目前每季度在TETR.IO举办。欢迎加入联赛群762189914报名和了解赛事的更多信息\n另见 #赛事赞助",
        link="tetriswiki.cn/p/TSL",
    },
    {
        word="pptn;ppt比赛;ppt2比赛",
        title="PPT2全国锦标赛 (PPT National)",
        text="创办于2021年，是一年一度的中国PPT2赛事。欢迎加入联赛群762189914或延迟块比赛群102111599报名和了解赛事的更多信息\n另见 #赛事赞助",
        link="tetriswiki.cn/p/PPTN",
    },
    {
        word="tecn;tec比赛;te:c比赛;效应比赛",
        title="TE:C全国锦标赛 (TE:C National)",
        text="创办于2021年，是一年一度的中国TE:C赛事。欢迎加入联赛群762189914或延迟块比赛群102111599报名和了解赛事的更多信息\n另见 #赛事赞助",
        link="tetriswiki.cn/p/TECN",
    },
    {
        word="猪猪杯",
        title="猪猪杯",
        text="Kirask创办的新人赛性质的群内比赛",
    },
    {
        word="tqs;茶服快速瑞士制;茶服瑞士制;快速瑞士制",
        title="茶服快速瑞士制 (TOS Quick Swiss)",
        text="创办于2019年，是不定期举办的茶服(TOS)赛事，目前已停办",
        link="tetriswiki.cn/p/TQS",
    },
    {
        word="tsa;方块研究奖;研究奖;年度颁奖",
        title="方块研究奖 (Tetris Study Awards)",
        text="创办于2023年，是中国方块社区的年度颁奖活动，记录和表彰每年的优秀玩家与出色成绩。活动由flore举办，欢迎联系主办方了解更多信息或投稿奖项提名\n另见 #奖金池",
        link="tetriswiki.cn/p/TSA",
    },
    {
        word="ctwc",
        title="Classical Tetris World Championship",
        text="创办于2010年，比赛使用NES版俄罗斯方块，有很多有趣的历史和故事",
        link="tetriswiki.cn/p/CTWC",
    },
    {
        word="lpm;bpm;ppm;pps;kpm;kps",
        title="速度",
        text="Line per Min，每分钟消行数\nPiece/Block/Drop per Min/Sec，每分钟/每秒落块数\nKey per Min/Sec，每分钟/每秒按键数",
        detail="不同游戏中的“LPM”含义可能不同，虽然写的是行数但可能实际用的是块数/2.5，以此忽略掉对战模式中垃圾行带来的干扰",
    },
    {
        word="kpp;按键效率",
        title="Key per Piece",
        text="每块按键数，体现玩家按键效率高低，操作是否繁琐\n与多余操作数量相关但并不完全挂钩，学习 #极简操作 提升操作效率可以降低此数字",
    },
    {
        word="apm;spm",
        title="Attack(Sent) per Min",
        text="每分钟攻击(送出)行数\n对手先打来垃圾行自己抵消时不计入送出，但仍然计攻击",
    },
    {
        word="dpm",
        title="Dig per Min",
        text="每分钟挖掘行数，玩家每分钟向下挖掘的垃圾行数\n另外一些游戏中dpm表示Drop per Min，相当于Piece per Min，每分钟落块数",
    },
    {
        word="adpm;vs",
        title="Atk & Dig per Min",
        text="每分钟攻击+挖掘行数，衡量玩家对战水平的指标，比APM更准确一些。在TETR.IO中叫“VS Score”的数据实质与ADPM相同，只是考虑到数据大小从每分钟调整为每100秒（也就是Atk & Dig per 100s）",
    },
    {
        word="apl;效率;app;攻击效率",
        title="Attack per Line(Piece)",
        text="每行(块)攻击数，衡量消行-攻击的效率，例如消四打4➗4行=1效；消二打1➗2行=0.5效\n另见 #按键效率",
    },
    {
        word="md;misdrop;mishold;失误",
        title="Misdrop",
        text="误放，由于各种原因导致不小心把块放错了地方，简称MD",
    },
    {
        word="das通俗;asd通俗",
        title="ASD通俗",
        text="打字时按住o，你会看到：oooooooooo…\n在时间轴上：o—————o-o-o-o-o-o-o-o-o…\n其中—————就是asd（自动移动延迟），-就是asp（自动移动间隔）\n另见 #ASD/ASP",
    },
    {
        word="asd;asp;asd/asp;das;arr",
        title="ASD/ASP",
        text="ASD（曾叫DAS）指从“按下移动键时动一格”到“开始自动移动”之间的时间\nASP（曾叫ARR），指“每次自动移动”之间的时间，单位可以是f(帧)或者或者ms(毫秒)，1f≈16.7ms\n另见 #ASD通俗 #ASD设置引导",
        link="tetriswiki.cn/p/DAS",
        detail="Auto-Shift-Delay，自动移动延迟；Auto-Shift-Period，自动移动间隔",
    },
    {
        word="asd设置引导;asd设置;asd引导;asd教程;asd调节;das设置引导;das设置;das引导;das教程;das调节",
        title="ASD设置引导",
        text="学会极简操作后推荐ASP=0，ASD=4~6（具体看自己的手部协调性）\n新人如果实在觉得太快可以适当增加一点ASD，但ASP要改的话强烈建议不要超过2",
        detail="最佳调整方法：ASD越小越好，小到依然能准确区分单点/长按为止；ASP能0就0，游戏不允许的话就能拉多小拉多小",
    },
    {
        word="asd打断;das打断;dcd;das cut;das cut delay;das取消",
        title="ASD打断",
        text="不同游戏中的具体机制可能不同，但目的基本都是为了让方块控制不那么容易“滑”",
        detail="此处仅解释Techmino中的机制：当玩家的操作焦点转移到新方块的瞬间，减小（或重置）ASD计时器，让自动移动不立刻开始，以此减少“移动键松开晚了导致下一块刚出来就飞走”的情况。其他游戏可能会在不同的时机影响ASD计时器",
    },
    {
        word="sdf;软降倍率",
        title="软降倍率",
        text="Soft Drop Factor，软降速度倍率\n几乎所有官块和TETR.IO中，“软降”的实际效果是当软降键被按住时，方块受到的重力变为原来的若干倍，SDF就是这个变大的倍数",
    },
    {
        word="tas",
        title="Tool-Assisted Speedrun (Supergaming)",
        text="简称tas，使用特殊软件/工具在仅仅不破坏游戏规则（游戏程序层面的规则）的条件下进行游戏\n一般用于冲击理论值或者达成各种有趣的目标用来观赏",
    },
    {
        word="timing",
        title="Timing",
        text="Time作动词时的动名词形式，意为抓时机。在方块中基本是根据双方形势决定自己的策略选择时机攻击，或者故意吃下对手的攻击来给对手输出更多伤害",
        detail="Timing可以一定程度上提高对战的优势，但这是偏后期的内容，有看双方场框分析形势的精力不如把自己的场地看明白，提速提效的收益更大",
    },
    {
        word="sub",
        title="sub",
        text="英语词缀，在……之下\n常用于成绩，不说项目默认是40L，单位通常可省略，比如40行sub30(秒)，1000行sub15(分钟)",
        detail="例：39.95s是sub40，40.1s不是sub40\n不建议使用sub62之类的用法，本身就是用来大致成绩，61秒说60秒也没差\n一分钟左右的成绩精确到5~10s就可以了，30s往下再精确到1s才比较合适",
    },
    {
        word="freestyle;free",
        title="Freestyle",
        text="自由发挥，常用于freestyle TSD (T2)，指不用固定的堆叠方式而是随机应变完成20TSD。比用LST或者垃圾分类完成的20 TSD的难度要大，成绩也更能代表实战水平",
    },
    {
        word="glhf",
        title="Good luck have fun",
        text="“祝好运 玩得开心”，打招呼用语，可以原样回复",
    },
    {
        word="golf",
        title="glhf的整活版本",
    },
    {
        word="gg;ggs",
        title="Good game(s)",
        text="“打得不错”，游戏结束时的常用语，可以原样回复",
    },
    {
        word="ggwp",
        title="Good game(s), well played",
        text="“打得不错”，游戏结束时的常用语，可以原样回复",
    },
    {
        word="eggs",
        title="ggs的整活版本",
    },
    -- 消除
    {
        word="消四;quad;quadruple;techrash",
        title="消四",
        text="一次消除四行",
        detail="官方游戏中的消四和游戏同名也叫Tetris。有的非官方游戏考虑到版权问题会使用Quad替换，也有些保留了这个传统会安排一个特殊的名称，例如Techmino里的Techrash",
    },
    {
        word="mini",
        title="Mini Spin",
        text="一些游戏会使用Mini标签来对部分Spin进行弱化，不同游戏的判定差异很大且通常很复杂，建议只记住常见形状即可",
    },
    {
        word="tss;tsd;tst;t1;t2;t3",
        title="TSS/TSD/TST",
        text="T-Spin Single/Double/Triple，使用T方块Spin并消除1/2/3行，也称T1/T2/T3。其中T3需要旋转系统支持才可能打出",
    },
    {
        word="b2b;back to back",
        title="Back to Back",
        text="简称B2B，连续的消行都是特殊消行（Spin或消四），中间不夹杂普通消行",
    },
    {
        word="all spin;all-spin;全旋;全旋转",
        title="All-Spin",
        text="规则名，指用所有方块进行Spin消除都能获得奖励，而不是通常仅T-Spin才能打出攻击(T-Spin Only)\n另见 #All-Mini",
    },
    {
        word="all mini;all-mini",
        title="All-Mini",
        text="IO专有的All-Spin的一个亚种，给所有方块增加了不可移动判定，但除了T块三角判定之外的spin全都视为mini（基础攻击=行数-1，计B2B）。此规则已默认用于TL和QP",
    },
    {
        word="ospin;o-spin",
        title="O-Spin",
        text="由于O块旋转不变只能左右移所以经常被卡住，于是就有了O-Spin这个梗，有人做视频有人做游戏，慢慢地也形成了一种文化",
        link="dunspixel.github.io/ospin-guide",
    },
    {
        word="全消;全清;ac;pc;all clear;perfect clear;bravo",
        title="All Clear",
        text="消除场地上所有的方块，也叫Perfect Clear，全消，或全清\n另见 #Half Clear #Color Clear #全消开局",
    },
    {
        word="半全消;半全清;hc;hpc;half clear",
        title="Half Clear",
        text="Techmino限定，All Clear的外延，“下方有剩余方块”的全消（特别地，如果只消1行则必须不剩余玩家放置的方块），能打出一些攻击和防御（）\n另见 #Color Clear",
    },
    {
        word="color clear;颜色消除;颜色清除",
        title="Color Clear",
        text="TETR.IO限定，All Clear的外延，消除场地上所有彩色的方块（垃圾行通常是灰色的）\n另见 #Half Clear",
    },
    {
        word="攻击计算;攻击表;计算攻击;伤害计算;伤害表;计算伤害",
        title="攻击计算",
        text="每个游戏的攻击计算方式各有不同，此处提供一个现代块较通用的攻击计算方法：\n普通消除：消1/2/3行打0/1/2\n特殊消除：消四打4，T-spin消1/2/3行打2/4/6（两倍行数），如果上一次消除也是特殊消除则为b2b，多打1\n连击：差异较大，激进些01234，保守些001122334+\n全消：差异较大，打4~10都有\n另见 #io攻击计算",
    },
    {
        word="io攻击;io攻击计算;io攻击表;io伤害计算;tetr.io攻击;tetrio攻击",
        title="tetr.io攻击计算",
        text="QP和TL略有不同，大致如下：\n普通消1/2/3行打0/1/2，消四打4，旋消1/2/3打2/4/6（mini同普通消除），B2B+1\nB2Bx4开始充能（QP从1开始，TL从4开始），特殊消除计数+1，普通消除打出充能数伤害\n每一连击让下次攻击额外加0.25倍基础伤害，如二连消一接消四=0+0+4*1.5=6\n全消在QP打3计两次特消，TL打5计一次特消（不和spin叠加）",
    },
    -- 旋转方法和旋转系统
    {
        word="spin;tspin;t-spin",
        title="Spin",
        text="使用旋转将方块卡进一些不能直接移动进入的位置（根据具体语境也可能会指同时消行了的），通常会有额外的分数/攻击加成\n另见 #三角判定 #不可移动判定 #Mini #All-Spin",
        detail="具体判定规则不同游戏不一样，例如一个常见的规则（三角判定）是当T方块在锁定前的最后一个操作是旋转，并且锁定后旋转中心对应的四个斜角位置有三个不是空气，那么这就是一个T-Spin",
    },
    {
        word="大外;大外回旋",
        title="大外回旋",
        text="指在 #SRS 环境下，Z或S块靠一个“枕头”（而不是类似T3的“屋檐”）触发(0,-2)的踢墙进入洞中的操作",
    },
    {
        word="tri-corner;三角;三角判定",
        title="三角判定",
        text="Spin的判定方法之一，也是Guideline唯一指定的判定方法\n对于T块，当方块锁定前的最后一次运动是旋转且旋转中心的四个斜角位置有三个不是空气，那么就是Spin",
        detail="除T外的其他方块并不存在像T块那样的四个“角”，但在一些官方游戏的技术细节中可以扒出它们的“角”的位置，应该也是有内部规范的。例如S/Z的四个“角”是S/Z平放时和方块左右侧直接接触的四个点位",
    },
    {
        word="fin;neo;iso;特殊t2;可移动t2",
        title="Fin/Neo/Iso",
        text="三类特殊T2的名字，受不同具体规则影响，在不同的游戏内的效果可能不一样，通常没有实战价值",
    },
    {
        word="immobile;不可移动;不可移动判定;卡块;卡块判定",
        title="不可移动判定",
        text="Spin的判定方法之一，只要方块锁定时处于不可再平移的位置，那么就是Spin",
    },
    {
        word="踢墙;踢墙表;旋转系统;rs;rotation system",
        title="旋转系统",
        text="现代方块游戏中，方块一般能绕着固定的旋转中心旋转："..CQ.img(Config.extraData.imgPath.."旋转中心.gif").."如果旋转后和场地或墙壁有重合，会根据一些规则尝试移动方块到附近的空位来让旋转成立而不是卡住转不动\n另见 #SRS #BiRS",
        detail="(类)SRS旋转系统通常根据【从哪个方向转到哪个方向】选取一个偏移列表（也叫踢墙表），方块根据这个列表进行位置偏移（这个过程叫踢墙），于是就可以钻进入一些特定形状的洞。不同旋转系统的具体踢墙表可以在各大Wiki查到",
    },
    {
        word="朝向;方块朝向;direction",
        title="方块朝向",
        text="在(类)SRS旋转系统中需要说明方块朝向的时候，“朝下”“竖着”等词描述太模糊，所以使用0-R-2-L来表示方块从原位开始顺时针转一圈的四个状态",
        detail="通常见于SRS踢墙表的行首，0→L表示原位逆时针转一次到L状态，0→R表示原位顺时针转一次到R状态，2→R代表从180°状态逆时针转一次到R状态",
    },
    {
        word="asc rs;ascension rs",
        title="ASC Rotation System",
        text="ASC块使用的旋转系统，所有块所有形状只根据旋转方向（顺时针和逆时针）使用两个对称的表，可达范围大致是两个方向±2",
    },
    {
        word="birs;bias rs",
        title="Bias Rotation System",
        text="Techmino原创旋转系统，基于XRS和SRS设计，有“指哪打哪”的特性",
        detail="当左/右/下(软降)被按下并且那个方向顶住了墙，会在旋转时添加一个额外偏移（三个键朝各自方向加1格），和基础踢墙表叠加（额外偏移和叠加偏移的水平方向不能相反，且叠加偏移的位移大小不能超过√5）。如果失败，会取消向左右的偏移然后重试，还不行就取消向下的偏移\nBiRS相比XRS只使用一个踢墙表更容易记忆，并且保留了SRS翻越地形的功能",
    },
    {
        word="c2rs;cultris2 rs",
        title="Cultris II Rotation System",
        text="Cultris II原创的旋转系统，所有旋转共用一个表：左1→右1→下1→左下→右下→左2→右2（注意左永远优先于右）",
    },
    {
        word="srs;super rs;super rotation system",
        title="Super Rotation System",
        text="现代方块最常用的旋转系统，也是不少自制旋转系统的设计模板",
        detail="在SRS中，每个方块有四个朝向，每个朝向时可以向顺逆两个方向旋转（SRS并不包含180°旋转），总共4*2=8种动作对应8个偏移表，方块旋转失败时会根据偏移表的内容尝试移动方块让旋转成立，具体数据可以去各大Wiki查",
        link="tetriswiki.cn/p/Super_Rotation_System",
    },
    {
        word="srs plus;srs+",
        title="SRS+",
        text="SRS的拓展版，注意不同游戏中的SRS+可能不同，但大体上都是调整I块和增加180°踢墙",
    },
    {
        word="trs;tech rs;techmino rs",
        title="Techmino Rotation System",
        text="Techmino原创旋转系统，基于SRS增加了不少实用踢墙，还修补了SZ卡死等小问题",
        detail="每个五连块也基本按照SRS的Spin逻辑单独设计了踢墙表，更有神奇O-spin等你探索~",
    },
    {
        word="ars",
        title="Arika Rotation System",
        text="TGM系列使用的旋转系统，所有3*2的块都以对齐底边的方式旋转，踢墙表很弱只有左右1，三代给T和I增加了一点点上踢",
    },
    {
        word="xrs",
        title="X Rotation System",
        text="T-ex原创旋转系统，引入了“按住方向键换一套踢墙表”的设定（在对应的方向需要顶住墙），让“想去哪”能被游戏捕获从而转到玩家希望到达的位置",
        detail="其他旋转系统无论踢墙表怎么设计，块处在某个位置时旋转后最终只能按固定顺序测试，这导致不同的踢墙是竞争的，若存在两个可能想去的位置就只能二选一，XRS解决了这个问题",
    },
    -- 堆叠
    {
        word="堆叠;stack",
        title="堆叠",
        text="一般指将方块无缝隙地堆起来。需要玩家有预读Next的能力，可以练习不使用Hold，十个消四完成40L模式",
    },
    {
        word="平衡;平衡法",
        title="平衡法",
        text="（可能不准确）普通T2槽需要两侧同高，平衡法指玩家控制空列两侧高度使其一致（平衡），以便构造T旋的方法",
    },
    {
        word="奇偶;奇偶性;斜奇偶;斜奇偶性;纵奇偶;纵奇偶性;四色奇偶;四色奇偶性;parity",
        title="(斜)奇偶性",
        text="指在堆叠过程中一些的数学不变量，可以解释如“为什么出现台阶形后很多块都放不下去”等现象。虽然实战中通常没那么多精力进行计算，但这个理论能导出一些好用的知识点，具体内容详见wiki",
        detail="还有纵奇偶、横奇偶、四色奇偶等特殊变种，在连续PC等特殊项目的理论研究中会用到",
        link="tetriswiki.cn/p/parity",
    },
    {
        word="捐赠;donate;donation",
        title="捐赠",
        text="指刻意临时堵住（可以消四的）洞做T-Spin，打出T-Spin后就会解开，是比较进阶的保持/提升火力的技巧\n有时候只要堵住了个坑，即使不是消四的洞也会用这个词",
    },
    {
        word="削减;skim;skimming",
        title="削减",
        text="指有意识地通过特定的普通消行改善地形，例如消四堆叠时用普通消行整地等待I块、对战时用特定技巧把地形削成T-Spin形状",
    },
    {
        word="1w;2w;3w;wide",
        title="N-Wide",
        text="指有N列空格的(连击)楼\n另见#s1~4w #c1~4w",
    },
    {
        word="s1w;90堆叠;09堆叠",
        title="Side 1 Wide",
        text="旁边空1列，传统方块游戏中常见的消四打法",
        detail="在现代方块对战中新手可以使用，是基础的达到1apl的方法，不过在高手场出场率不高，因为效率低，容易被对面一波打死，故只在极少数情况合适的时候用",
    },
    {
        word="s2w",
        title="Side 2 Wide",
        text="旁边空2列，常见的连击打法",
        detail="难度很低，现代方块对战中新手可以使用，结合Hold可以很轻松地打出大连击。高手场使用不多，因为准备时间太长，会被对面提前打进垃圾行，导致连击数减少或者暴毙，效率也没有特别高，故一套打完也不一定能杀人",
    },
    {
        word="s3w",
        title="Side 3 Wide",
        text="旁边空3列，比2w少见一些的连击打法，能打出的连击数比2w多，但是难度略大容易断连",
    },
    {
        word="s4w",
        title="Side 4 Wide",
        text="旁边空4列，较特殊的连击方法\n另见 #c4w",
        detail="因为空得特别多所以能打出很高的连击，每多堆一行就能多连击一次从而实现接近20连击，不过需要游戏拥有比较强大的 #旋转系统，否则会大幅降低连击成功概率\n另见 #N-Res",
    },
    {
        word="c1w",
        title="Center 1 Wide",
        text="中间空1列，一种实战里消4同时辅助打TSD的打法，需要玩家理解“平衡法”，熟练之后可以轻松消四+T2输出",
    },
    {
        word="c2w;c3w",
        title="Center 2/3 Wide",
        text="中间空2/3列，一种可能的连击打法（通常不单独使用）",
    },
    {
        word="c4w;吃四碗",
        title="Center 4 Wide",
        text="中间空四列，比s4w在对战中有更大的优势",
        detail="在 #s4w 的基础上利用了 #死亡判定 机制，可以更放心堆高而不用太担心被瞬间顶死。属于稍不平衡策略（尤其在开局时），打多了千篇一律还容易以弱胜强，所以c4w成为了部分游戏中约定的“禁招”，滥用容易招致批评\n另见 #N-Res",
    },
    {
        word="n-res",
        title="N-Residual",
        text="N-剩余，指4w连击楼底部留几个方格，常用的是3-Res和6-Res",
        detail="3-Res路线少比较好学，成功率也很高，实战完全够用，6-Res路线多更难用，但是计算力很强的话比3-Res更稳\n如果不用3/6-Res，次选是5-Res，最后才是4-Res",
    },
    {
        word="63;63堆;63堆叠;36;36堆;36堆叠",
        title="6–3堆叠",
        text="指左边6列右边3列的堆叠方式。在玩家有足够的计算能力后可以减少堆叠所用的按键数（反之可能甚至会增加），是主流的用于减少操作数的高端40L堆叠方式，左6右3的原因与出块位置是中间偏左有关",
    },
    {
        word="72;72堆;72堆叠;27;27堆;27堆叠",
        title="7-2堆叠",
        text="左边七列右边两列的堆叠方式。最常见的7-2堆叠是用来打20TSD的LST",
    },
    {
        word="81;81堆;81堆叠;18;18堆;18堆叠;8-1 stacking;1-8 stacking",
        title="8-1堆叠",
        text="左边八列右边一列的堆叠方式。在对战中，这是所有空一列(1w)堆叠策略中最难维持 B2B 的一种\nTETR.IO有一项挑战性成就，就是使用8-1或1-8堆叠进行10次消四，完成40行",
    },
    {
        word="54;54堆;54堆叠;45;45堆;45堆叠",
        title="5-4堆叠",
        text="左边五列右边四列的堆叠方式，#c1w 的一种",
    },
    -- 序列
    {
        word="7bag;bag7;bag",
        title="7-Bag出块",
        text="一种出块方式，从开局起每7个块是7种形状各一个，避免了很久不出某个块和某个块来得特别多，现代方块普遍使用该规则，是一些战术的基础\n例：ZSJLTOI ZJOLIST",
        link="tetriswiki.cn/p/Bag_Randomizer",
    },
    {
        word="his;his4;h4r6",
        title="History出块",
        text="一种出块方式，例如h4r6 (His4 Roll6)是在随机新块的时候若和最近4次已经生成的Next中有一样的就重新随机，直到和那4个都不一样或者已经随机了6次",
        link="tetriswiki.cn/p/Nintendo_Randomizer",
        detail="这是早期对纯随机出块的一大改进，大大减小了连续出几个SZ(洪水)的概率，但偶尔还是会很久不出现某一块比如I，导致发生干旱",
    },
    {
        word="hispool",
        title="HisPool出块",
        text="一种出块方式，History Pool，his算法一个比较复杂的分支，在理论上保证了干旱时间不会无限长，最终效果介于His和Bag之间",
        link="tetriswiki.cn/p/TGM_Randomizer",
        detail="在His的基础上添加了一个Pool(池)，在取块的时候his是直接随机和历史序列（最后4次生成的next）比较，而HisPool是从Pool里面随机取（然后补充一个最旱的块增加他的概率）然后和历史序列比较",
    },
    {
        word="c2出块;cultris2出块",
        title="C2出块",
        text="（七个块初始权重设为0）把七个块的权重都除以2然后加上0~1的随机数，哪个权重最大就出哪个块，然后将其权重除以3.5\n循环",
    },
    {
        word="干旱;drought",
        title="干旱",
        text="经典块术语，指长时间不来I方块(长条)。现代方块使用的Bag7出块规则下平均7块就会有一个I，理论极限两个I最远中间隔12块，严重的干旱不可能出现",
    },
    -- 其他
    {
        word="tetrimino;tetromino;tetramino;四连块;四联块;四连方块;四联方块;形状;方块形状",
        title="四连块",
        text="四个正方形共用边连接成的形状，在不允许翻转的情况下共有七种，根据形状命名为Z S J L T O I"..CQ.img(Config.extraData.imgPath.."七块.jpg"),
    },
    {
        word="pentamino;pentomino;五连块;五联块;五连方块;五联方块",
        title="五连块",
        text="类似四连块但增加到五个正方形，在不允许翻转的情况下共有18种，命名方案不统一，其中一套是S5 Z5 P Q F E T5 U V W X J5 L5 R Y N H I5",
    },
    {
        word="一连块;二连块;三连块;六连块;七连块;八连块;九连块;二十六连块",
        text="别闹",
    },
    {
        word="配色;颜色;方块颜色;标准配色;方块配色",
        title="方块配色",
        text="七种块的颜色通常使用同一套彩虹配色：Z-红 L-橙 O-黄 S-绿 I-青 J-蓝 T-紫\n是 #Guideline 规则的一部分",
    },
    {
        word="预览;下一个;next",
        title="预览",
        text="场地旁边的一个区域，显示了后边几个即将出现的块",
    },
    {
        word="移动;move",
        title="移动",
        text="使用方向键（或者自己设置的按键）可以左右移动“当前方块”\n另见 #ASD",
    },
    {
        word="旋转;rotate",
        title="旋转",
        text="使用方向键（或者自己设置的按键）可以旋转“当前方块”\n另见 #旋转系统",
    },
    {
        word="暂存;hold;交换",
        title="暂存",
        text="将手上的方块和Hold槽里的交换。用来调整块序，更容易摆出你想要的形状",
    },
    {
        word="硬降;软降;瞬降",
        title="软降 & 硬降",
        text="方块下移的操作有几种：\n硬降：将方块立刻下移到底并锁定\n软降：将方块下移但不锁定\n瞬降：软降的变种，将方块瞬间下移到底但不锁定",
    },
    {
        word="深降;deepdrop",
        title="深降",
        text="允许方块向下穿越地形进入地下的空洞",
    },
    {
        word="预输入;buffered input;irs;ihs;ims;提前旋转;提前暂存;提前移动;提前输入;提前操作",
        title="预输入",
        text="Buffered Input（也叫Initial ** System，提前【XX】系统），比如在方块还没有出现的时候提前按下(或按住)旋转键，方块就会在出现后立刻旋转",
        detail="优秀的操作密集型游戏通常会有预输入系统，能降低对玩家操作精度的要求，扩大完美操作的输入窗口，显著提升游戏手感，还可能衍生出更多有深度的机制和技巧",
    },
    {
        word="挖掘;dig",
        title="挖掘",
        text="指消除由对手或系统送来的灰色垃圾行",
    },
    {
        word="攻击;进攻;防守;防御;攻防",
        title="对战攻防",
        text="攻击：通过消除给对手发送垃圾行；\n防御（相杀）：用攻击抵消别人送来但还没上涨的垃圾行；\n反击：故意吃下对手的攻击（不抵消）然后再进行反击\n另见 #攻击计算",
    },
    {
        word="连击;combo;ren;连消",
        title="连击",
        text="连续落块并完成消除。从第二次起称为 1 Combo，攻击数取决于具体游戏\n“REN”的说法来源于日语的“連”(れん)",
    },
    {
        word="spike",
        title="Spike",
        text="爆发攻击，指短时间内打出大量的攻击，一些游戏有Spike计数器，可以看到自己短时间内打出了多少攻击",
    },
    {
        word="block out;lock out;top out;死亡;死亡判定",
        title="死亡判定",
        text="现代方块普遍使用几条死亡判定：窒息/锁定在外/超高",
        detail="窒息(Block Out)：新出的方块和场地内已有块重叠（c4w对比s4w的优势，被顶18行都不会死）；\n锁定在外(Lock Out)：方块锁定时完全在场地的外面（20行以上）；\n超高(Top Out)：场地内现存方块总高度大于40\n注：窒息几乎在所有游戏中都被使用，其他的就不一定",
    },
    {
        word="缓冲区",
        title="缓冲区",
        text="指10×20可见场地之上的21~40行（如果有）。垃圾行顶起后两侧堆高的方块可能会超出屏幕但并不影响方块生成，还可能会重新消下来，所以场地的实际高度是超过20的，一般为40就够用",
    },
    {
        word="等级;下落速度;重力;gravity",
        title="下落速度",
        text="一般用*G表示方块的下落速度，指方块每帧往下移动多少格，一秒落一格就是1/60G（默认60fps）\n另见 #20G #场地重力",
    },
    {
        word="20g",
        title="20G",
        text="现代方块的最高下落速度(无限)，瞬间到底、下落过程完全不可见，会让方块无法跨越壕沟或攀爬台阶",
        detail="因为一般场地就是20高，所以20G的意思其实同∞G\n一些游戏中ASP调成0可能可以让方块飞跃山谷，但考虑“高重力”这个项目的玩法，其实不该如此，例如Techmino中20G的优先级比移动高一层，ASP=0的“瞬间移动”中途也会受到20G的影响掉入深坑",
    },
    {
        word="锁定延迟;lock delay;锁延",
        title="锁定延迟",
        text="方块“碰到地面”到“锁定”之间的时间。经典块仅方块下落一格时刷新倒计时，而现代方块里往往任何操作都能重置计时器，所以一直操作就可以拖延时间。（重置次数有限，一般是15次，不允许无限拖下去）",
    },
    {
        word="生成延迟;spawn delay;are",
        title="生成延迟",
        text="“上一个方块锁定完成”到“下一个方块出现”之间的时间",
        detail="ARE名称来自“あれ”（惊讶语气词 常伴随停顿）",
    },
    {
        word="消行延迟;clear delay;line clear delay;line are",
        title="消行延迟",
        text="方块锁定并消行时，“消行动画”占据的时间",
    },
    {
        word="hypertap;hypertapping;超连点;连点",
        title="Hypertap",
        text="主要用于NES方块的指法，快速震动手指，实现比长按更快速+灵活的高速单点移动",
        detail="主要在NES方块的高难度下（因为ASD不可调而且特别慢，高速下很容易md导致失败，此时手动连点就比自动移动更快）或者受特殊情况限制不适合用自动移动时使用",
    },
    {
        word="rolling;轮指",
        title="Rolling",
        text="主要用于NES方块的指法，通过轮流敲击手柄完成更快的连点，用于ASD/ASP设置非常慢时的高重力（1G左右）模式",
        detail="先把手柄（键盘……可能也行吧）悬空摆好，比如架在腿上，要连点某个键的时候一只手虚按按键，另外一只手的几根手指轮流敲打手柄背面，“反向按键”实现连点。这种控制方法可以让玩家相对更简单地获得比直接抖动手指的Hypertap（详见超连点词条）更快的控制速度\n此方法最先由CheeZ发明，现在被所有顶级NES方块玩家采用，顶级玩家速度可达30Hz",
    },
    {
        word="双旋",
        title="双旋",
        text="会使用顺时针/逆时针两个旋转键，原来要转三下的情况可以反向转一下就够，减少繁琐操作，这也是学习Finesse的必要前提",
    },
    {
        word="三旋",
        title="三旋",
        text="会使用顺/逆时针/180°旋转三个旋转键，任何方块只需旋转一次即可\n但由于180°旋转并不是所有游戏都有，且对速度提升的效果不如从单旋转双旋显著所以一般不强制要求\n另见 #双旋",
    },
    {
        word="极简;finesse;极简操作",
        title="极简操作",
        text="用最少的按键数将方块移到想去的位置的技术，能提升操作效率、节约时间、减少Misdrop\n越早学习越好，由于具体操作方法不太直观，不推荐自己研究，可以先找教程视频学然后多练习，刚开始快慢不重要，准确率第一，熟练后自然就快了\n另见 #训练营 一款专门学习极简的游戏",
        detail="一般说的极简不考虑带软降/高重力/场地很高的情况，仅研究空中移动/旋转后硬降。绝对理想的“极简”建议使用“最少操作数/按键数”表达",
    },
    {
        word="1kf;一键到位;一键极简",
        title="1kf",
        text="一键到位（One Key Finesse，简称 1kf，直译「一键极简」）是一种特殊的方块控制方式。组合所有10列的水平位置与4种旋转状态，用40个键足以覆盖所有的落块选择，使得把块落在任意位置都只需一次按键",
    },
    {
        word="科研",
        title="科研",
        text="指在低重力（或无重力）的单人模式里慢速思考如何构造各种T-Spin，是一种练习方法",
    },
    {
        word="骨块;bone;bone block",
        title="骨块",
        text="最早的方块游戏使用的方块样式。早期电脑屏幕不能显示图片只能打字，所以用两个方括号[　]表示一格方块，方括号长得像骨头所以叫骨块",
        detail="基于骨块的特点，Techmino中的骨块被重新定义为“低亮度+边缘不清晰”的，不利于玩家辨识方块形状的贴图",
    },
    {
        word="隐形;半隐;全隐",
        title="隐形",
        text="隐形指方块放置后会变得不可见的规则，一般会根据方块锁定到完全消失的具体时长区分“半隐”（锁定约几秒后才消失）和“全隐”（锁定后立刻消失，或是有很短的消失动画）",
    },
    {
        word="场地重力;重力连锁;cascade",
        title="场地重力",
        text="（仅小部分游戏可能包含此规则）四格方块每一小格和相邻的格子有连接关系，连起来的几个格整体会受到重力影响，悬空时会往下落，可以像游戏Puyopuyo一样构造复杂的连锁消除",
    },
    {
        word="输入延迟",
        title="输入延迟",
        text="玩家按下键盘到游戏接收到信号其实一定会有几毫秒到几十毫秒不等的延迟，若过大就会很影响游戏手感\n这个延迟会受各种因素影响，若出现临时的增大，可以尝试重启设备/关闭后台程序/接通电源等操作缓解",
    },
    {
        word="tgm;tgm系列;tetris the grand master;tetris grand master",
        title="TGM系列",
        text="聚焦于高重力快节奏玩法的街机方块游戏系列，是20G、段位、大于号、铁门等概念的源头，甚至有相对独立的社区\n另见 #tgm1~4",
    },
    {
        word="秘密段位;secret grade;大于号;小于号;>;<",
        title="秘密段位",
        text="出自TGM系列的彩蛋玩法。拼图拼出“每行仅有一个洞且排成大于号的图形”。最高目标是完成19行并封口",
    },
    {
        word="gm",
        title="Grand Master",
        text="出自TGM系列的段位名称，全系列都有模式可以考段得到GM\n另见 #tgm段位",
    },
    {
        word="tgm段位",
        title="TGM段位",
        text="一代段位：S1~S9 GM\n二代段位：S1~S9 M GM\n三代段位：9~1 S1~S9 M1~M9 M MK MV MO MM GM\n四代段位：每个模式都有独立段位系统，详见 tetris.wiki/AE",
    },
    {
        word="zone",
        title="Zone",
        text="TE:C中的特色机制，消行充能后可以激活进入无敌模式，期间无重力，填满的行不消除而是移到场地底部，堆满或者倒计时结束时退出，一次性消除所有填满的行",
    },
    {
        word="cc;cold clear",
        title="Cold Clear",
        text="一个AI的名字\n由MinusKelvin开发，原用于PPT",
    },
    {
        word="zzz;zzzbot;zzztoj",
        title="ZZZ (Bot)",
        text="一个AI的名字\n由研究群群友zzz（奏之章）开发，运行效率极高",
    },
    {
        word="moch;mochbot",
        title="Moch (Bot)",
        text="一个AI的名字\n由国外块友luke开发",
        link="https://discord.gg/quFzc7BHxM",
    },
    {
        word="延迟",
        text="你可能在找：#延迟块 #输入延迟 #锁定延迟 #消行延迟 #生成延迟",
    },
    {
        word="延迟块;无延迟块;无延迟",
        title="延迟/无延迟块",
        text="“延迟块”和“无延迟块”是一组没有明确定义的对立概念，大致是指刷新/消除方块时是否有无法操作的动画时间，有的话就称为“延迟块”，游戏节奏会比无延迟块慢一些",
    },
    {
        word="现代块;现代方块;modern tetris;经典块;经典方块;classical tetris;classic tetris",
        title="现代/经典块",
        text="“现代方块”和“经典方块”是一组没有明确定义的对立概念，更多信息见下面这个文章",
        link="github.com/MrZ626/modern_tetris_cn_community/blob/main/modern_stacker.md",
    },
    {
        word="俄罗斯方块;俄方;特趣思",
        title="俄罗斯方块",
        text="Tetris类游戏在中文区的普遍叫法，官方中文名其实是特趣思（然而没人用）\n“俄罗斯方块”是早年传入中国时被传开的民间翻译，网络上有时也会泛指包含“方格+消除”要素的游戏如《1010》，小心歧义",
    },
    {
        word="tetris",
        title="Tetris™",
        text="#TTC 的商标，同时也是“消除四行”的名字\n另见 #消四",
        detail="含义是Tetra（四，古希腊语词根）+Tennis（网球 游戏原作者喜欢的运动）\n现在商标权在TTC (The Tetris Company)手上，任天堂、世嘉、EA等公司只是获得了TTC授权才开发游戏，并不拥有Tetris这一商标",
    },
    {
        word="tetris plus;tetris+",
        title="消5+",
        text="部分 #官块 中有机制允许一次消除五行或更多，这种超过四行的消除名统一是Tetris+",
    },
    {
        word="官块",
        title="“官方游戏”",
        text="官方游戏指由Tetris商标持有者TTC授权的游戏\n另见 #TTC",
    },
    {
        word="guideline;gl;基准;准则;基准规则;官方规则",
        title="Guideline",
        text="#TTC 内部使用的一套Guideline（基准、准则）手册，详细规定了他们所要求的“Tetris”游戏在技术、营销上的各种细则，包括了场地尺寸、按键布局、方块颜色、出块规则、死亡判定等",
        detail="这套规定保证了21世纪后新出的官方方块游戏都拥有不错的基础游玩体验，再也不是曾经的一款游戏一个规则，跨游戏的经验和手感完全无法通用了。不过代价是所有的官方方块游戏也都被强制要求按照这套手册设计，新的设计不一定会被TTC官方人员认可\n目前所有的专业方块游戏也都依然保留了这套规则中与游戏规则相关的大多数设计",
    },
    {
        word="ttc;the tetris company;官方;俄罗斯方块公司;授权",
        title="The Tetris Company",
        text="俄罗斯方块公司，简称TTC，拥有游戏版权和Tetris商标，更多疑问见下面这个文章",
        link="github.com/MrZ626/modern_tetris_cn_community/blob/main/legal_issues.md",
    },
    {
        word="Z块",
        title="Z块（不是克利夫兰Z）",
        text="#Guideline 规范中的基础 #四连块，颜色为红色，和 #S块 互为镜像\n（是我的幸运形状哦）",
    },
    {
        word="S块",
        title="S块（不是罗德岛Z）",
        text="#Guideline 规范中的基础 #四连块，颜色为绿色，和 #Z块 互为镜像",
    },
    {
        word="J块",
        title="J块（不是蓝色瑞克）",
        text="#Guideline 规范中的基础 #四连块，颜色为蓝色，和 #L块 互为镜像",
    },
    {
        word="L块",
        title="L块（不是橘色瑞克）",
        text="#Guideline 规范中的基础 #四连块，颜色为橙色，和 #J块 互为镜像",
    },
    {
        word="T块",
        title="T块（不是小T）",
        text="#Guideline 规范中的基础 #四连块，颜色为紫色\n是唯一能打出 #tspin 消除的块",
    },
    {
        word="O块",
        title="O块（不是粉碎男孩）",
        text="#Guideline 规范中的基础 #四连块，颜色为黄色\n是唯一旋转前后不变的块",
    },
    {
        word="I块",
        title="I块（不是英雄）",
        text="#Guideline 规范中的基础 #四连块，颜色为青色\n是唯一能 #消四 的块",
    },
    {
        word="屋檐;枕头",
        title="屋檐/枕头",
        text="屋檐和枕头分别是典型的T3/S3(Z3)中为了让方块能触发对应踢墙的局部结构\n另见 #T3 #大外回旋",
    },
    {
        word="克利夫兰z;罗德岛z;蓝色瑞克;橘色瑞克;橙色瑞克;小t;粉碎男孩;英雄;cleveland z;rhode island z;blue rick;blue ricky;orange rick;orange ricky;teewee;smashboy;hero",
        text="该系列方块名称源自玩家的恶搞，七种块的官方名称都以单字母命名且只有这一种叫法",
    },
}
---@type Zict.Entry[]
local pattern={
    {
        word="定式;开局定式;opener",
        title="开局定式",
        text="定式一般指开局定式，是可以在开局时使用的套路堆叠方法，快速做出想要的消行\n一些常用技巧、复合构造和固定堆叠方法则有时可能被称为“中局定式”",
        link="tetriswiki.cn/p/T-Spin_Methods",
        detail="能称为定式的摆法要尽量满足以下至少2~3条：\n能适应大多数块序\n输出高，尽量不浪费T块\n很多方块无需软降，极简操作数少\n有明确后续，分支尽量少\n\n注：7bag随机器极大降低了随机性增强了确定性，才让定式成为可能",
    },
    {
        word="中局;中局定式",
        title="中局定式",
        text="“中局定式”是“开局定式”的衍生词，指在游戏中场容易注意到的一些堆叠方案\n另见 #开局定式",
    },
    -- 消歧义
    {
        word="tki",
        title="TKI 消歧义",
        text="tki是发明了多个定式的玩家\n另见 #TD攻击 #开局TKI堆叠 #TKI-3开局",
    },
    -- 复合构造
    {
        word="mt;mt cannon;mini triple;mini triple cannon;mt炮",
        title="MT炮",
        text="一个mini t1接t3的复合构造，形状类似 #STSD 加一行\n另见 #万花筒（另一种mini t1接t3的复合构造）",
        link="tetriswiki.cn/p/MT_Cannon",
    },
    {
        word="kaslideoscope;万花筒",
        title="万花筒",
        text="一个mini t1接t3的复合构造，形状独特\n也有人认为是 #MT炮 的变种",
        link="tetriswiki.cn/p/Kaslideoscope",
    },
    {
        word="sd cannon;single double;single double cannon;sd炮",
        title="SD炮",
        text="一个t1接t2的复合构造\n如果寻找的是t1接t2接8L PC的开局定式，请见 #SDPC",
        link="tetriswiki.cn/p/SD_Cannon",
    },
    {
        word="windsor;windsor sd;温莎;温莎sd",
        title="温莎SD",
        text="一个t1接t2的复合构造，在t2上盖一行用t1消除留下屋檐",
        link="tetriswiki.cn/p/Windsor_SD",
    },
    {
        word="double dagger;fractal;分形;双刃剑;双剑",
        title="双剑",
        text="两个或更多t2纵向对齐在同一列、共享屋檐的复合构造\n双刃剑是错误翻译，不要用",
        link="tetriswiki.cn/p/Double_Dagger",
    },
    {
        word="cut copy;千鳥格子;千鸟;千鸟格子",
        title="千鸟格子",
        text="一个两连t2的复合构造，其中一个t2被切开，另一个t2偏移一列插入中间",
        link="tetriswiki.cn/p/Cut_Copy",
    },
    {
        word="uncut copy",
        title="Uncut Copy",
        text="一个两连t2的复合构造，一个t2偏移一列在另一个t2之上\n也有人认为这只是在一个t2上加一个 #STMB 捐赠",
        link="tetriswiki.cn/p/Uncut_Copy",
    },
    {
        word="stsd;super t-spin double;super tspin double",
        title="STSD",
        text="一个两连t2的复合构造，形状近似于t3",
        link="tetriswiki.cn/p/STSD",
    },
    {
        word="imperial cross;皇十;皇家十字",
        title="皇家十字",
        text="一个两连t2的复合构造，形状为一个十字",
        link="tetriswiki.cn/p/Imperial_Cross",
    },
    {
        word="dt;dt cannon;double triple cannon;dt炮",
        title="DT炮",
        text="一个t2接t3的复合构造，来自极其著名的同名定式 #DT炮开局",
        link="tetriswiki.cn/p/DT_Cannon",
    },
    {
        word="bt;beta;bt炮;beta炮",
        title="BT炮",
        text="一个t2接t3的复合构造，来自同名定式 #BT炮开局",
        link="tetriswiki.cn/p/BT_Cannon",
    },
    {
        word="dt 2;dt cannon 2;double triple cannon 2;dt炮2;dt炮二号",
        title="DT炮二号",
        text="一个t2接t3的复合构造，是 #DT炮 的变种",
        link="tetriswiki.cn/p/DT_Cannon_2",
    },
    {
        word="td;td attack;cspin;c-spin;td攻击",
        title="TD攻击",
        text="一个t3接t2的复合构造，有大量使用该形状的开局定式",
        link="tetriswiki.cn/p/TD_Attack",
    },
    {
        word="tst tower;t3 tower;t3塔;tst塔",
        title="T3塔",
        text="两个或更多t3纵向对齐在同一列、共享屋檐的复合构造\n另见不断重复做t3塔的堆叠模式 #无限T3",
        link="tetriswiki.cn/p/TST_Tower",
    },
    {
        word="polymer;polymer tspin;polymer t-spin;聚合型tspin;聚合型t-spin",
        title="聚合型T-Spin",
        text="多个特殊t2（iso neo fin）的复合构造的统称，包括海藻糖、曲二糖、尤格·索托斯等\n也包括大量开局定式，不过可能仅供观赏",
        link="tetriswiki.cn/p/Polymer_T-Spin",
    },
    {
        word="trinity;三连;三连炮",
        title="Trinity",
        text="一个三连t2的复合构造，形状有两种，都是在t2上搭 #STSD",
        link="tetriswiki.cn/p/Trinity",
    },
    {
        word="dt stsd;dt cannon stsd;dt炮stsd",
        title="DT STSD",
        text="一个三连t2的复合构造，以 #DT炮 的方式切开 #STSD 插入t2",
        link="tetriswiki.cn/p/DT_STSD",
    },
    {
        word="bt stsd;bt cannon stsd;bt炮stsd",
        title="BT STSD",
        text="一个三连t2的复合构造，以 #BT炮 的方式切开 #STSD 插入t2",
        link="tetriswiki.cn/p/BT_STSD",
    },
    {
        word="dt 2 stsd;dt cannon 2 stsd;dt炮二号stsd",
        title="DT 2 STSD",
        text="一个三连t2的复合构造，以 #DT炮二号 的方式切开 #STSD 插入t2",
        link="tetriswiki.cn/p/DT_2_STSD",
    },
    {
        word="impeldown",
        title="Impeldown",
        text="一个三连t2的复合构造，在t2上搭建 #皇家十字",
        link="tetriswiki.cn/p/Impeldown",
    },
    {
        word="black cross;黑色十字",
        title="黑色十字",
        text="一个三连t2的复合构造，把 #双剑 的上层改造成 #皇家十字",
        link="tetriswiki.cn/p/Black_Cross",
    },
    {
        word="nil cross;nil-cross;零号十字",
        title="零号十字",
        text="一个t3接t2接t2的复合构造，在 #皇家十字 上搭建t3",
        link="tetriswiki.cn/p/Nil-Cross",
    },
    {
        word="king crimson;绯红之王",
        title="绯红之王",
        text="一个t3接t2接t2的复合构造，在 #STSD 上搭建t3",
        link="tetriswiki.cn/p/King_Crimson",
    },
    {
        word="st cannon;single triple;st炮;rifle;步枪;dstsd;magic key;魔法钥匙;stsd+;dna;trehalose;海藻糖;kojibiose;曲二糖;iso trelahose;iso-trelahose;iso海藻糖;yog-sothoth;yog sothoth;尤格索托斯",
        text="不常用的复合构造，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 技巧·削减
    {
        word="plowshare;ploughshare;wc plowshare;wc ploughshare;犁刃;锄之刃",
        title="锄之刃",
        text="一个倒扣JL块消一行把t1补成t2的削减技巧",
        link="tetriswiki.cn/p/WC_Ploughshare",
    },
    {
        word="qtk",
        title="QTK",
        text="一个在2*3空地中竖放SZ块做出t2地形的削减技巧",
        link="tetriswiki.cn/p/QTK",
    },
    {
        word="boomerang;回旋镖",
        title="回旋镖",
        text="一个旋入JL块挽救被破坏的 #STSD 的削减技巧",
        link="tetriswiki.cn/p/Boomerang",
    },
    {
        word="super spiral;超螺旋",
        title="超螺旋",
        text="一个旋入JL块制造t3地形的削减技巧，可能偏观赏性",
        link="tetriswiki.cn/p/Super_Spiral",
    },
    {
        word="链锯;shallow grave;浅坟;deja vu;既视感;nuki;枋;横梁;crush;grim grotto;sz passage;sz通道;may;背面t3;背面tst",
        text="不常用的削减技巧，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 技巧·捐赠
    {
        word="stmb;stmb cave",
        title="STMB Cave",
        text="一个在3列宽地形上挂SZ块做凌空t2的捐赠技巧",
        link="tetriswiki.cn/p/STMB_Cave",
    },
    {
        word="st;st捐;st捐赠",
        title="ST捐赠",
        text="一个竖放SZ块做凌空t2的捐赠技巧\n不断重复这一捐赠就是 #ST堆叠",
        link="tetriswiki.cn/p/ST",
    },
    {
        word="kaidan;阶段;阶梯;阶梯捐;阶梯捐赠",
        title="阶梯捐赠",
        text="一个在阶梯状崎岖地形上竖放SZ块做t2的捐赠技巧\n实际上就是 #ST捐赠",
        link="tetriswiki.cn/p/Kaidan",
    },
    {
        word="yoshihiro;yoshihiro sd;yoshihiro堆叠;yoshihiro捐赠",
        title="Yoshihiro",
        text="一个mini t1接t2的常见技巧",
        link="tetriswiki.cn/p/Yoshihiro",
    },
    {
        word="shachiku train;社畜;社畜列车;社畜捐;社畜捐赠",
        title="社畜列车",
        text="一个组合使用SL或JZ块做出两连t2的捐赠技巧",
        link="tetriswiki.cn/p/Shachiku_Train",
    },
    {
        word="blockade;闭塞",
        title="闭塞",
        text="一个组合使用SZ或JL块在t2上凌空搭建t2的捐赠技巧",
        link="tetriswiki.cn/p/Blockade",
    },
    {
        word="anchor;anchor set;锚;锚捐;锚式捐赠",
        title="锚式捐赠",
        text="一个在堆叠不完整的情况下使用JL块完成消四的捐赠技巧",
        link="tetriswiki.cn/p/Anchor_Set",
    },
    {
        word="escalator;escalator loading;电梯;电梯捐;电梯捐赠;tdd;purple rain;紫雨;air;floating;t3斜塔;special triple triple;stt;sky prop;doomerang;毁旋镖",
        text="不常用的捐赠技巧，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    --技巧·思路与持续堆叠
    {
        word="parapet;栏杆",
        title="栏杆",
        text="一种故意把t2改成t1以便打开主洞接后续消四的做法\n可以持续不断进行栏杆t1，例如LT堆叠",
        link="tetriswiki.cn/p/Parapet",
    },
    {
        word="lst;lst stacking;lst堆叠",
        title="LST堆叠",
        text="一种极常见的堆叠模式，维持2-7堆叠地形，组合使用LS块与JZ块不断进行固定方法的t2，技术好的玩家可以近乎无限循环",
        link="tetriswiki.cn/p/LST_Stacking",
    },
    {
        word="st stacking;st堆叠",
        title="ST堆叠",
        text="一种常见的堆叠模式，不断重复做同样的 #ST捐赠 t2，是马拉松等高重力模式下的出色策略，技术好的玩家可以近乎无限循环",
        link="tetriswiki.cn/p/ST_Stacking",
    },
    {
        word="infinite t3;infinite tst;t3永久机关;tst永久机关;永续t3;永续tst;无限t3;无限tst",
        title="无限T3",
        text="一种常见的堆叠模式，不断重复做 #T3塔，是官方游戏常见的刷分策略，技术好的玩家可以近乎无限循环",
        link="tetriswiki.cn/p/Infinite_TST",
    },
    {
        word="hamburger;汉堡;汉堡堆叠",
        title="汉堡堆叠",
        text="一种堆叠模式，不断使用S或Z块做边列捐赠t1，逐渐会留下ST或ZT颜色层层交替的地形类似多层汉堡，适合在PPT中对抗噗哟玩家",
        link="tetriswiki.cn/p/Hamburger",
    },
    {
        word="snake;snaking;蛇行;蛇形;hyper fractal;究极分形;zipper;拉链",
        text="不常用的堆叠模式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    {
        word="机心;鸡心;机械之心;mech;mech heart;mech hearts;mechanical hearts;mechanical heart",
        title="机械之心",
        text="一种堆叠模式，在allspin规则下能无限循环并产生大量火力，因包含巨量心形组合而得名",
        detail="因其适配tetr.io的qp2模式规则，在进行一些后续开发后被用于打破了不少纪录。此过程中游戏策划多次增加针对性规则以对抗，攻防战持续至今未彻底结束",
        link="tetriswiki.cn/p/Mechanical_Heart",
    },
    {
        word="柠檬汽水工厂;柠檬工厂;机械柠檬;机柠",
        title="柠檬汽水工厂",
        text="机心的一个变种，只用S/Z拼成的柠檬形状进行消除",
        link="tetriswiki.cn/p/%E6%9F%A0%E6%AA%AC%E6%B1%BD%E6%B0%B4%E5%B7%A5%E5%8E%82",
    },
    -- 开局定式·第一包mini
    {
        word="hebomai spin;hbm spin;hebomai炮;fiddlesworth;mtd;mini triple double;joystick;摇杆;nyaspin;xz cannon;xz炮;mdf;mini double fractal",
        text="不常用的mini开局定式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 开局定式·第一包t1
    {
        word="sailboat;sst ship;帆船",
        title="帆船",
        text="一个开局定式，第一包凌空t1，第二包t1，第三包t2",
        link="tetriswiki.cn/p/Sailboat",
    },
    {
        word="singleyou;sdpc",
        title="SDPC",
        text="一个开局定式，第一包凌空t1，第二包t2，大概率8行PC\n与 #Stickspin #SDPC Spin 非常相似",
        link="tetriswiki.cn/p/SDPC",
    },
    {
        word="stick;stickspin",
        title="Stickspin",
        text="一个开局定式，第一包凌空t1，第二包t2，然后搭建 #TD攻击\n与 #SDPC 非常相似",
        link="tetriswiki.cn/p/Stickspin",
    },
    {
        word="sdspin;sdpc spin",
        title="SDPC Spin",
        text="一个开局定式，第一包凌空t1，第二包t2，然后多种接续\n是 #SDPC 的变体",
        link="tetriswiki.cn/p/SDPC_Spin",
    },
    {
        word="邪炮",
        title="邪炮",
        text="一个开局定式，第一包凌空t1，第二包t2，然后搭建 #TD攻击",
        link="tetriswiki.cn/p/JA_Cannon",
    },
    {
        word="hachispin;hachi cannon;28;28炮;二八炮",
        title="二八炮",
        text="一个开局定式，第一包凌空t1，第二包t3，然后多种接续",
        link="tetriswiki.cn/p/Hachispin",
    },
    {
        word="mr.t-spin;mr tspin;mr.t-spin's std;mr tspin's std;mr.t-spin的std",
        title="Mr.T-Spin的STD",
        text="一个开局定式，第一包凌空t1，第二包t3，第三包t2",
        link="tetriswiki.cn/p/Mr._T-Spin's_STD",
    },
    {
        word="doubleyou;pwn's std;pwn的std;dolphin;海豚;misfire;kermspin;surrealist s;超现实主义s;tenespin;hummingbird;蜂鸟;seagull;海鸥;submarine;潜艇;last;old key;旧钥匙;icebreaker;curveball;弧线球;skim cannon;削减炮;kerr loop;ksd;kvodeth sd;secspin;spachispin;齿磨sd;sure fd;speedboat;快艇;pokemino;pokemino's std;pokemino的std",
        text="不常用的t1开局定式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 开局定式·第一包t2
    {
        word="tki3;tki-3;开幕tsd;开幕t2;开局tsd;开局t2;tki-3开局",
        title="TKI-3开局",
        text="一个开局定式，I块为底，第一包t2，后续大量接续，极其常用",
        link="tetriswiki.cn/p/TKI-3",
    },
    {
        word="mko;mko stacking;mko堆叠",
        title="MKO堆叠",
        text="一个开局定式，JL块为底，第一包t2，后续大量接续",
        link="tetriswiki.cn/p/MKO",
    },
    {
        word="ajanba t2;ajanba tsd",
        title="Ajanba TSD",
        text="一个开局定式，I块为底，第一包t2，后续大量接续",
        link="tetriswiki.cn/p/Ajanba_TSD",
    },
    {
        word="no1;no.1;number 1;number one;数字1;数字一",
        title="Number One",
        text="一个开局定式，第一包凌空t2，留下数字“1”形状的地形",
        link="tetriswiki.cn/p/Number_One",
    },
    {
        word="flamingo;火烈鸟",
        title="火烈鸟",
        text="一系列开局定式，OS或OZ块为核心，第一包凌空t2",
        link="tetriswiki.cn/p/Flamingo",
    },
    {
        word="ddpc",
        title="DDPC",
        text="若干开局定式的t2接t2接6行PC路线\n有这个路线的定式包括 #TKI-3开局 #Ajanba TSD 等",
        link="tetriswiki.cn/p/DDPC",
    },
    {
        word="albatross;信天翁",
        title="信天翁",
        text="两个开局定式（特别型与TSD），第一包凌空t2，后续接t3接t2（特别型）或接t2接t3（TSD）",
        link="tetriswiki.cn/p/Albatross",
    },
    {
        word="pelican;鹈鹕",
        title="鹈鹕",
        text="一个开局定式，SZ块叠放，第一包凌空t2",
        link="tetriswiki.cn/p/Pelican",
    },
    {
        word="perfect dt;完美dt;glitter brooch;captain;captain stacking;captain堆叠;reliable t2;reliable tsd;rich ddp;dodo;渡渡鸟;dragon;dragon sp;dragon special;龙;龙特别型;coon dragon;coon-dragon;428 cannon;428炮;black tea cannon;红茶炮;mochi's anger;mochi之怒;trustworthy dt",
        text="不常用的t2开局定式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 开局定式·第一包堆叠第二包t2
    {
        word="gassho;合掌;合掌tsd",
        title="合掌TSD",
        text="一个开局定式，SZ块相对竖放，第一包堆叠，第二包t2，然后多种接续并有较低概率4行PC",
        link="tetriswiki.cn/p/Gassho_TSD",
    },
    {
        word="dt opener;dt cannon opener;dt炮开局",
        title="DT炮开局",
        text="一个开局定式，第一包堆叠，然后搭建 #DT炮 ，非常著名",
        link="tetriswiki.cn/p/DT_Cannon_Opener",
    },
    {
        word="bt opener;beta opener;bt cannon opener;bt炮开局",
        title="BT炮开局",
        text="一个开局定式，第一包堆叠，然后搭建 #BT炮 ，可以五包PC",
        link="tetriswiki.cn/p/BT_Cannon_Opener",
    },
    {
        word="mechanical;mechanical t2;mechanical tsd;机械t2;机械tsd",
        title="机械T2",
        text="一系列每包摆法固定、可以不断做出t2的定式，有v1v2v3v4多个版本，不过高度会不断增高无法永远持续",
        link="tetriswiki.cn/p/Mechanical_TSD",
    },
    {
        word="antifate;antifate tsd;greenwich;greenwich cannon;格林尼治炮;i-rin tsd;I凛TSD;3d cannon;3d炮;over future;超未来;h cannon;hstsd;H炮;qt;qt cannon;qt炮;et;et cannon;et炮;ok cannon;okey cannon;ok炮;szdt;ct;ct scan;ct scan stacking;ct扫描堆叠;claw machine",
        text="不常用的第一包堆叠第二包t2开局定式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 开局定式·第一包堆叠第二包t3
    {
        word="tki stacking;tki堆叠;开局tki堆叠",
        title="开局TKI堆叠",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击。是发明了该形状的定式",
        link="tetriswiki.cn/p/TKI_Stacking",
    },
    {
        word="gamushiro;gamushiro stacking;gamushiro堆叠",
        title="Gamushiro堆叠",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。最早流行的TDPC定式",
        link="tetriswiki.cn/p/Gamushiro_Stacking",
    },
    {
        word="mountain;mountainous stacking;mountainous stacking 1;mountainous stacking 2;mountainous stacking 3;ms1;ms2;ms3;山岳;山岳堆叠;山岳1;山岳2;山岳3;山岳一;山岳二;山岳三;山岳堆叠一号;山岳堆叠二号;山岳堆叠三号",
        title="山岳堆叠",
        text="一系列开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。有123三种，最常见的是2，在无延迟块极为流行的TDPC",
        link="tetriswiki.cn/p/Mountainous_Stacking_2",
    },
    {
        word="hachimitsu;hachimitsu cannon;honey;honey cup;蜂蜜;蜂蜜杯子;蜂蜜炮",
        title="蜂蜜炮",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。在延迟块性能非常出色的TDPC",
        link="tetriswiki.cn/p/Hachimitsu_Cannon",
    },
    {
        word="stray;stray cannon;迷走;迷走炮",
        title="迷走炮",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。在延迟块性能非常出色的TDPC",
        link="tetriswiki.cn/p/Stray_Cannon",
    },
    {
        word="satsuki;satsuki stacking;皋月;皋月堆叠",
        title="皋月堆叠",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。适合延迟块刷分的TDPC",
        link="tetriswiki.cn/p/Satsuki_Stacking",
    },
    {
        word="kisaragi;kisaragi stacking;如月;如月堆叠",
        title="如月堆叠",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。适合延迟块刷分的TDPC",
        link="tetriswiki.cn/p/Kisaragi_Stacking",
    },
    {
        word="pc-spin;pc spin;pc-spin okey;pc spin okey;pc-spin okey version;pc spin okey version",
        title="PC-Spin",
        text="两个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。原版性能不够好，最常见的是Okey Version变体，适合延迟块刷分的TDPC",
        link="tetriswiki.cn/p/PC-Spin_(Okey_Version)",
    },
    {
        word="dot;dot cannon;点炮",
        title="点炮",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。主要特点是前两包100%成功的TDPC",
        link="tetriswiki.cn/p/Dot_Cannon",
    },
    {
        word="bakery;bakery td",
        title="Bakery TD",
        text="一个开局定式，第一包堆叠，然后搭建 #TD攻击 ，高概率8行PC。路线简单且上限高的TDPC",
        link="tetriswiki.cn/p/Bakery_TD",
    },
    {
        word="pancake;pancake stacking;松饼;松饼堆叠;kuromitsu;kuromitsu stacking;黑蜜;黑蜜堆叠;aitch;aitch stacking;aitch堆叠;olive;olive stacking;橄榄;橄榄堆叠;loyal td;yamaha;yamaha stacking;yamaha堆叠;rabbit;rabbit stacking;兔子堆叠;ruby;ruby stacking;红宝石堆叠;atlas;atlas stacking;atlas堆叠;gravity td;重力td;tandoori chicken;tandoori chicken stacking;riif;riif stacking;riif堆叠;(　ﾟдﾟ)ﾎﾟｶｰﾝ;(　ﾟдﾟ)ﾎﾟｶｰﾝ堆叠;dc-spin;dcspin;double c-spin;double cspin;quick tower;快塔;quick tower 2;快塔改;sewer;tzt cannon;tzt炮",
        text="不常用的第一包堆叠第二包t3开局定式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 开局定式·new tsd
    {
        word="fint;fint cannon;罚金炮",
        title="罚金炮",
        text="一个开局定式，第一包堆叠，第二包fin t2，第三包t3",
        link="tetriswiki.cn/p/FinT_Cannon",
    },
    {
        word="wolfmoon;wolfmoon cannon;wm cannon;狼月;狼月炮",
        title="狼月炮",
        text="一个开局定式，第一包堆叠，第二包fin t2，然后搭建 #Impeldown",
        link="tetriswiki.cn/p/WolfMoon_Cannon",
    },
    {
        word="maospin;intspin;godspin;godless spin;godless-spin;ajanba signature;ajanba签名",
        text="不常用的new tsd开局定式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 开局定式·不做T
    {
        word="pco;pc opener;perfect clear opener;全消开局;全清开局;开局全消;开局全清",
        title="全消开局",
        text="一个开局定式，约七成概率4行PC。最早的PC开局定式",
        link="tetriswiki.cn/p/PCO",
    },
    {
        word="grace;grace system;六巧板",
        title="六巧板",
        text="一个开局定式，约八成概率4行PC",
        link="tetriswiki.cn/p/Grace_System",
    },
    {
        word="jigsaw;jigsaw pc;jigsaw全消;jigsaw全清",
        title="Jigsaw 全消",
        text="一个开局定式，约七成概率4行PC。高概率做额外的t0可以多得分数",
        link="tetriswiki.cn/p/Jigsaw_PC",
    },
    -- 其他定式·不好分类
    {
        word="dpc",
        title="DPC",
        text="一系列中局定式的统称，使用前一包剩余的一块和两个整包。和8行PC配合可以完成循环",
        link="tetriswiki.cn/p/DPC",
    },
    {
        word="crowbar;sz cross;sz十字;outlogic sd;octupus tea cannon;octupus tea炮;catspin;sbsd",
        text="不常用的开局定式，详见链接",
        link="tetriswiki.cn/p/T-Spin_Methods",
    },
    -- 其他定式·乐
    {
        word="dubble",
        title="Dubble",
        text="一个开局定式，第一包快速做出消二以期断掉对手PC。半娱乐性定式",
        link="tetriswiki.cn/p/Dubble",
    },
    {
        word="最强;最强炮",
        title="最强炮",
        text="一个开局定式，流程长达10包，做出7个不同的T旋。娱乐性定式",
        link="tetriswiki.cn/p/Strongest_Cannon",
    },
    {
        word="horse;horse opener;马;马开局",
        title="马",
        text="一个开局定式，用第一包搭起马的形状。纯观赏娱乐性定式",
        link="tetriswiki.cn/p/Horse",
    },
    {
        word="sus;sus opener;among us;among us opener",
        title="Sus",
        text="一个开局定式，用第一包搭起游戏Among Us主角的形状。纯观赏娱乐性定式",
        link="tetriswiki.cn/p/Sus",
    },
    {
        word="missile;导弹;导弹发射",
        title="导弹发射！",
        text="一个开局定式，用四包搭起巨大的导弹形状。纯观赏娱乐性定式",
        link="tetriswiki.cn/p/Missile",
    },
    {
        word="aoiro;aoiro炮",
        title="Aoiro炮",
        text="一个开局定式，拥有理论上最低的0.12%PC率。娱乐性定式",
        link="tetriswiki.cn/p/Aoiro_Cannon",
    },
}
---@type Zict.Entry[]
local game={
}
for _,d in next,(FILE.load('task/game_db.lua','-luaon')) do
    local tags={}
    if d[1]==2 then ins(tags,"🔥🔥") end
    if d[1]==1 then ins(tags,"🔥") end

    if d[8]+d[9]+d[10]==0 then
        ins(tags,"其他平台")
    elseif d[8]<2 and d[9]<2 and d[10]<2 then
        ins(tags,"需要模拟器")
    else
        if d[8]==2 then ins(tags,"📱") end
        if d[9]==2 then ins(tags,"🌐") end
        if d[10]==2 then ins(tags,"🖥") end
    end

    if d[2]==2 then ins(tags,"音画炫酷") end
    if d[3]==2 then ins(tags,"免费") end
    if d[3]==1 then ins(tags,"内购") end
    if d[3]==0 then ins(tags,"买断") end
    if d[4]==2 then ins(tags,"创新") end
    local m=d[5]..d[6]
    ins(tags,
        m=="22" and "多人 单人" or
        m=="20" and "多人" or
        m=="02" and "单人" or
        m=="21" and "主多人" or
        m=="12" and "主单人" or
        "?"
    )
    if d[7]==2 then ins(tags,"可改键") end
    if d[7]==1 then ins(tags,"半可改键") end
    if d[7]==0 then ins(tags,"不可改键") end
    if d[11]==2 then ins(tags,"参数可调") end
    if d[12]==2 then ins(tags,"官方") end
    ins(game,{
        word=d[14],
        title=d[15],
        text=table.concat(tags," ").."\n"..d[17],
        detail=d[18] or nil,
        link=d[16]~="" and d[16] or nil,
    })
end

---@type Zict.Entry[]
local extra_mode={
    {
        word="marathon;马拉松;马拉松模式",
        title="马拉松模式",
        text="#Guideline 规定官方Tetris的三个必备模式之一，源自于经典块的玩法，重力和得分倍率逐渐增加，考察生存能力和得分效率。绝大多数游戏中是15级/150行",
    },
    {
        word="40l;40line;40lines;40行;sprint;time attack;竞速;竞速模式",
        title="竞速模式/40行模式",
        text="#Guideline 规定官方Tetris的三个必备模式之一，考察消除固定行数的用时。一般是消40行，没有其他限制",
    },
    {
        word="ultra;time trial;限时打分;限时极限;限时打分模式;限时极限模式",
        title="限时打分模式",
        text="#Guideline 规定官方Tetris的三个必备模式之一，考察固定时间内的得分或消行数。一般是2或3分钟，没有其他限制",
    },
    {
        word="zen;禅;禅模式",
        title="禅模式",
        text="（无尽）休闲模式，灵感很可能来自宝开早年游戏。方块里的此模式都会被设计成没有速度要求，但是否无尽不一定",
    },
    {
        word="mph",
        title="Memoryless-Previewless-Holdless",
        text="一个游戏模式，纯随机块序+无Next+无Hold，目标通常是完成40L，非常考验玩家反应速度",
    },
    {
        word="blitz;blitz模式",
        title="Blitz模式",
        text="TETR.IO结合马拉松与限时打分两大传统模式的新规则限时打分，考察2分钟内的得分，但是等级/重力/得分倍率逐渐增加\n另见 #Tetris Blitz",
    },
    {
        word="tetra league;TL;排位;天梯;s2;tl s2",
        title="Tetra League",
        text="TETR.IO的全球排名对战模式，系统随机匹配实力相近的玩家，输赢会影响段位分、段位、排名\n目前是s2赛季，相比s1把堆b2b加伤换成了surge机制\n另见 #TL段位",
    },
    {
        word="段位;TL段位;TL段;D;D+;C-;C;C+;B-;B;B+;A-;A;A+;S-;S;SS;U;X;X+;D段;D+段;C-段;C段;C+段;B-段;B段;B+段;A-段;A段;A+段;S-段;S段;SS段;U段;X段;X+段",
        title="Tetra League段位",
        text="TETR.IO中TL模式的段位分（TR）范围是0~25000（由内部的glicko分和rd综合计算），每次变动后会按排名在总玩家数中的占比刷新段位\n段位从低到高依次是：D(+) C(±) B(±) A(±) S(±) SS U X(+)\n另见 #TL段位比例",
        detail="很久没打会随时间增加rd值，超过100后段位会重新变为未定段（问号）\ns2的TR中位数改为了10000，拉开顶端玩家差距\n段位不实时更新，只在游玩后按总排名刷新，所以有个额外规则是打赢后哪怕按实际排名应该掉段也不会掉，打输同理",
    },
    {
        word="段位比例;段位百分比;TL段位比例;TL段位百分比",
        title="TL段位比例",
        text="X(+): 前0.2/1%\nU/SS: 前5/11%\nS±: 前17/23/30%\nA±: 前38/46/54%\nB±: 前62/70/78%\nC±: 前84/90/95%\nD(+): 前97.5/100%",
    },
    {
        word="countdown;倒计时;倒计时模式",
        title="Countdown模式",
        text="TE:C中的一个单人模式，每若干块后天上会自动掉下I块（位置提前提示），玩家要尽可能用这种I块消除行",
    },
    {
        word="purify;净化;净化模式",
        title="Purify模式",
        text="TE:C中的一个单人模式，类似于其他游戏的挖掘模式，目标是尽快消除更多垃圾行",
    },
    {
        word="mystery",
        title="Mystery模式",
        text="TE:C中的一个单人模式，系统会随机激活特殊机制（多数为负面），目标和马拉松一样",
    },
    {
        word="zone battle;zb",
        title="Zone Battle模式",
        text="TE:C中的一个对战模式，和正常对战相比引入Zone，期间垃圾行不会上涨且可以通过一次消除十几行打出巨量攻击",
    },
    {
        word="qp2;io qp2;qp;爬塔",
        title="TETR.IO QP2",
        text="随开随打的第二代快速游戏，发送攻击升级 #推进器，在 #疲劳时间 前打败对手爬升高度达到天顶之塔的第 #十层 ！\n另见 #Surge #速通 #QP2 Mod #qp16/tl30 [用户名] #io工具",
        link="github.com/MrZ626/modern_tetris_cn_community/blob/main/io_qp2_rule/full.md",
    },
    {
        word="天顶之塔;天顶塔;天穹塔;zenith tower;zenith",
        title="[QP2机制] 天穹塔",
        text="TETR.IO中QP2模式中的游戏背景，玩家得分爬高对应在塔中爬到更高的高度\n另见 #楼层",
    },
    {
        word="十层;楼层;f10;floor;floors",
        title="[QP2机制] 楼层",
        text="天穹塔的十层分别是：初始大厅、酒店(50m)、赌场(150m)、竞技场(300m)、博物馆(450m)、废弃办公楼(650m)、实验室(850m)、核心(1100m)、污染区(1350m)、神之境(1650m)",
    },
    {
        word="推进器;rank;csp;climb speed",
        title="[QP2机制] 推进器",
        text="爬塔增加高度时有一个倍率的加成，×0.25开始每升一级多0.25，不过等级会随着时间流失，级别越高越快\n每一级的颜色：无/红/橙/黄绿/蓝/紫/亮橙/青绿/青蓝/亮紫/白/白/…\n另见 #速通",
    },
    {
        word="hyperspeed;速通",
        title="[QP2机制] Hyperspeed",
        text="当玩家在1/2/3/4/5层时推进器等级就达到8/8/9/9/10级会进入速通模式，掉到6级时会退出速通模式\n进入速通模式时会出现致敬Bejeweled Twist的动画和专属速通音乐，达到十层时完成速通模式，会获得一个隐藏成就",
    },
    {
        word="疲劳;疲劳事件;疲劳时间;fatigue",
        title="[QP2机制] 疲劳事件",
        text="为了防止一局游戏过长，8分钟开始每分钟会多一个共五个负面效果：(8分钟)+2行实心垃圾，(9分钟)+25%受击倍率，(10分钟)+3行实心垃圾，(11分钟)+25%受击倍率，(12分钟)+5行实心垃圾\b效果原文见 #QP2 完整文档",
    },
    {
        word="蓄力攻击;surge;浪涌;浪涌充能;浪涌攻击",
        title="[QP2/TL机制] 蓄力攻击",
        text="达到B2B×4后会开始充能，非特殊消除时打出和充能数一样的攻击\nTLs2和QP2中都有此系统不过参数不同，TL中到B2B×4时直接从4充能开始，QP2中到达B2B×4时从1充能开始",
    },
    {
        word="混乱度;易挖度;messiness",
        title="[QP2机制] 混乱度&易挖度",
        text="混乱度越大，垃圾行洞位置变化概率越大；易挖度越大，垃圾行洞位置选取时越容易在好挖开的位置\n详细计算规则见 #QP2 完整文档",
    },
    {
        word="垃圾行保护",
        title="[QP2机制] 垃圾行保护",
        text="场地内的每一包含浅灰色格子的行会使`受击权重`减少0.5，至多减2.5（由于初始权重为3，所以开局会很少被打），每0.25秒刷新一次\n只在rMS rDH rAS这三个有初始场地的模式中使用",
    },
    {
        word="垃圾集中;messiness center",
        title="[QP2机制] 垃圾集中",
        text="此开关在连续洞位改变概率<=15%且在前5层内开启\n开启时，垃圾行洞位置一定不会在场地两旁的两列（10宽时就是只在中间六列）",
    },
    {
        word="多段攻击;windup",
        title="[QP2机制] 多段攻击",
        text="收到的单次攻击数值在8点及以上时，这个攻击会被特殊处理为带有预警的多段攻击，防止受击倍率后期很高时过于容易暴毙，详细规则见 #QP2 完整文档",
    },
    {
        word="受击权重;targeting factor",
        title="[QP2机制] 受击权重",
        text="玩家的“受击权重”数值会影响自身被攻击的概率，初始值为3，在3/5/7分钟时+1，详细规则见 #QP2 完整文档\n另见 #受击保护 #攻击对象",
        detail="版面闪红时会临时-1.5，部分逆位mod开启时场地里每有一行垃圾-0.5，至多-2.5",
    },
    {
        word="受击保护;targeting grace",
        title="[QP2机制] 受击保护",
        text="玩家的“受击保护”数值在受到攻击时增加和红条长度等量的数值，18封顶，该值会降低垃圾混乱度，随时间自动减少（楼层数越高和开启EX会更快），详细规则见 #QP2 完整文档\n另见 #受击权重",
    },
    {
        word="连续抵消;抵消惩罚;cancel streak;cancel sickness",
        title="[QP2机制] 连续抵消",
        text="玩家的“连续抵消”数值主要会在全程抵消垃圾行而不挖掘时增加然后触发一些特殊负面效果，防止玩家一直打循环定式抵消所有攻击，直接避开MS VL DH等mod效果，详细规则见 #QP2 完整文档",
        detail="【增加途径】抵消+N，PC+3，SZ旋时和前六次SZ里五次相同+2，双i块并排竖放场地边+3，每30s没减过+5，每75p没减过+5\n【降低途径】消垃圾清空，涨一行-3，ispin-2，消四-3，换列消四-4，换列SZ旋-2，换列JL旋-2\n【负面效果】增加受击、减少经验获取、红条激活更快、序列每包加入额外块",
    },
    {
        word="攻击对象",
        title="[QP2机制] 攻击对象",
        text="玩家无法决定自己的攻击对象，由服务器进行实时切换\n被人锁定的最终权重由服务器全权随时决定，完整算法未知，不过在游戏代码里有个debug公式：Tgt.Factor = max(0, 受击权重 + (位于榜一?2:0) - 受击保护*(受击保护+5)/50)`",
    },
    {
        word="攻击切片;切片;攻击犹豫;hesitated attack;hesitated;hesitate",
        title="[QP2机制] 攻击切片",
        text="任何玩家的单次攻击都要按4切分再发送，如10=4+4+2，多个切片打给同一个人时会重新合并，所以通常无感\n该机制应该是为了允许服务器把单次巨大攻击分配给多个玩家设计的",
        detail="如100surge切成25x4后，分配中途可以强制切换攻击目标，实现打给多个人，同时结合 #受击权重 等机制可以推测，服务器分配攻击时有理由直接根据受击保护/受击权重等值来决定切换攻击对象",
    },
    {
        word="困难模式",
        title="[QP2机制] 困难模式",
        text="EX或者任意逆位mod启用时开启\n禁用0连击普通消一+1攻击，禁用危险时临时降低受击权重",
    },
    {
        word="qp2 mod;qp mod;QP2模组;mod;模组;塔罗;塔罗牌",
        title="[QP2机制] Mod",
        text="Mod列表：专家(EX)、无暂存(NH)、混乱垃圾行(MS)、高重力(GV)、不稳定垃圾行(VL)、双洞垃圾行(DH)、隐形(IN)、All-Spin(AS)、双人(2P)\n另见 #EX/NH/...",
    },
    {
        word="EX;expert",
        title="[QP2模组] EX - Expert Mode 专家 （皇帝 The Emperor）",
        text="启用 #困难模式\n经验流失速度增加67%，抵消和消行不再增加经验\n垃圾行更快加载且瞬间出现，混乱度+，易挖度-",
    },
    {
        word="NH;nohold",
        title="[QP2模组] NH - No Hold 无暂存 （节制 Temperance）",
        text="禁用暂存",
    },
    {
        word="MS;messy;messier;messiness",
        title="[QP2模组] MS - Messier Garbage 混乱垃圾 （命运之轮 Wheel of Fortune）",
        text="混乱度++，易挖度--",
    },
    {
        word="GV", -- gravity
        title="[QP2模组] GV - Gravity 重力 （塔 The Tower）",
        text="0.5G开局，每上一层增加0.3G（格/帧）\n锁定延迟从30F开始随层数减少到16F",
    },
    {
        word="VL;volatile",
        title="[QP2模组] VL - Volatile Garbage 双倍垃圾 （力量 Strength）",
        text="受击倍率和抵消倍率都变为2倍（就是实际涨起的垃圾行翻倍，根据具体项目可能起正面作用）",
    },
    {
        word="DH;doublehole",
        title="[QP2模组] DH - Double Hole Garbage 双洞垃圾 （恶魔 The Devil）",
        text="每行垃圾行50%的概率在随机位置多一个洞",
    },
    {
        word="IN", -- invisible
        title="[QP2模组] IN - Invisible 隐形 （隐士 The Hermit）",
        text="自己放置的方块会隐形，整个场地每5秒闪烁一次",
    },
    {
        word="AS", -- allspin
        title="[QP2模组] AS - All-Spin 全旋 （魔法师 The Magician）",
        text="非T块的Spin不再判为mini，但不能连续进行两次左上角冒出相同的字的动作，只看mini、块名、行数（包括0），违反时罚一行特殊实心行，在合规消除[当前层数+5]次后转为普通垃圾行（单洞，位置随机）",
    },
    {
        word="2P;duo;DP",
        title="[QP2模组] 2P - Duo 双人 （恋人 The Lovers）",
        text="会员可以邀请其他人一起组队游玩\n收到攻击两个人一起吃，各自发送攻击和获取经验减半\n一个人死了后另一个人可以做任务复活队友，都死了时游戏结束",
    },
    {
        word="逆位mod;逆位",
        title="[QP2机制] 逆位Mod",
        text="所有mod均有高难度的逆位版本，需要携带每个mod走三万米解锁（r2P无需解锁），不能组合只能单独启用\n另见 #rEX/rNH/...",
    },
    {
        word="rEX;the tyrant;tyrant",
        title="[QP2模组] rEX - The Tyrant 暴君 （逆位专家）",
        text="在EX基础上，\n击杀奖励从15m降到8m，受击保护释放更快\n不再随时间自动爬升而是下坠，在一层停留60s后受击倍率+0.5%/s\n疲劳事件更早更严苛",
    },
    {
        word="rNH;asceticism",
        title="[QP2模组] rNH - Asceticism 禁欲 （逆位无暂存）",
        text="启用 #困难模式\n禁用暂存，纯随机序列，1预览，没有影子\nSpin全部计为Mini（基础攻击=消行数-1）\n垃圾行都变成2宽的样式",
    },
    {
        word="rMS;loaded dice",
        title="[QP2模组] rMS - Loaded Dice 铅骰 （逆位混乱垃圾）",
        text="启用 #困难模式\n混乱度++，消行延迟1.15秒\n初始场地为六个圈的图案，启用 #垃圾行保护",
    },
    {
        word="rGV;freefall",
        title="[QP2模组] rGV - Freefall 自由落体 （逆位重力）",
        text="启用 #困难模式\n开局就立刻加速到20G\n锁定延迟从24F开始随层数减少到11F",
    },
    {
        word="rVL;last stand",
        title="[QP2模组] rVL - Last Stand 顽抗 （逆位双倍垃圾）",
        text="启用 #困难模式\n受击倍率变为3倍\n14高场地，增加两个垃圾行洞位置预告\n垃圾易挖度锁定在一个很高的值，永远开启 #垃圾集中",
    },
    {
        word="rDH;damnation",
        title="[QP2模组] rDH - Damnation 天谴 （逆位双洞垃圾）",
        text="启用 #困难模式\n非T块不再判Spin，禁用攻击，需要挖垃圾行临时启用\n垃圾行为每行随机3~4个灰格，固定4行垃圾少了立刻出\n初始场地为12行棋盘垃圾行，启用 #垃圾行保护",
    },
    {
        word="rIN;the exile;exile",
        title="[QP2模组] rIN - The Exile 流亡者 （逆位隐形）",
        text="启用 #困难模式\n自己放置的方块会隐形，垃圾行只能看到最浅层的三行，开局收系统3行垃圾",
    },
    {
        word="rAS;the warlock;warlock",
        title="[QP2模组] rAS - The Warlock 邪术师 （逆位全旋）",
        text="启用 #困难模式\n所有非Spin消除都视为消一并改名为VOID\n连续相同消除判定改为同行数Spin就算同名，直接罚20行结束游戏\nB2B×4时从4充能开始且B2B加伤提升到+2，消0行的Spin也加B2B有伤害\n开局收10行散垃圾，混乱度++，启用 #垃圾行保护\n【反机心】到800m但挖掘垃圾行数小于5时禁止获得经验",
    },
    {
        word="r2P;bleeding hearts;bleeding heart;rDP",
        title="[QP2模组] r2P - Bleeding Hearts 流血之心 （逆位双人）",
        text="始于2025情人节的活动玩法，队友优先的Backfire，详细规则见 #QP2 完整文档",
    },
    {
        word="SB;snowball;snowball board",
        title="[QP2模组] SB - Snowball Board 雪球场地",
        text="始于2024圣诞节的活动玩法，场地尺寸逐渐增加，详细规则见 #QP2 完整文档",
    },
    {
        word="PN;the fool;fool",
        title="[QP2模组] rSB - Permafrost Board 永冻场地 （逆位雪球）",
        text="2025年愚人节活动玩法，五连块，详细规则见 #QP2 完整文档",
    },
    {
        word="rPN;a fool's errand;fool's errand;a fools errand;fools errand",
        title="[QP2模组] PN - Pentomino 五连 （愚者 The Fool）",
        text="2025年愚人节活动玩法，六连块，详细规则见 #QP2 完整文档",
    },
    {
        word="rSB;permafrost;permafrost board",
        title="[QP2模组] rPN - A Fool's Errand 愚蠢的徒劳 （逆位五连）",
        text="2025年圣诞节活动玩法，在SB基础上强制asd和asp=0.3，详细规则见 #QP2 完整文档",
    },
    {
        word="WC;workshop;workshop crafting;WS;elf",
        title="[QP2模组] WC - Workshop Crafting 玩具作坊 （匠人 The Craftsman）",
        text="2026年圣诞节活动玩法，拼图制作玩具来爬塔，详细规则见 #QP2 完整文档",
    },
}
---@type Zict.Entry[]
local contributor={
    {
        word="26f studio;26f;26楼;26楼工作室",
        text="是我家喵",
        link="26f.studio",
    },
    {
        word="T626;626;小z;Zita",
        text="喵喵？是我哦",
    },
    {
        word="T026;026;T26;MrZ;z酱",
        text="T026.MrZ，Techmino的主创、主程、音乐、音效、主美(?)\n也是另一个我喵！",
        link="space.bilibili.com/225238922",
    },
    {
        word="T1080;1080;Particle_G;ParticleG;pg",
        text="T1080.Particle_G，编写了Techmino的CI、主后端、程序",
    },
    {
        word="T114;114;flyz;flaribbit;小飞翔;fxg",
        text="T114.flyz，编写了Techmino的CI、后端",
        link="space.bilibili.com/787096",
    },
    {
        word="T1379;1379;Trebor",
        text="T1379.Trebor，编写和制作了Techmino的CI、后端、程序、音乐",
        link="space.bilibili.com/502473020",
    },
    {
        word="chno;C29H25N3O5;芙兰喵",
        text="制作了Techmino的UI/UX、音乐、周边美术",
    },
    {
        word="T7023;7023;Miya",
        text="T7023，块群吉祥物猫猫，制作了Techmino的插图、配音",
        link="space.bilibili.com/846180",
    },
    -- {
    --     word="T0210;T210;Mono",
    --     text="T0210，制作了Techmino的插图、配音",
    -- },
    {
        word="T056;flore;風洛霊;風洛霊flore",
        text="T056.flore，目前主办各项中文社区方块赛事，主办年度奖项活动，方块中文维基总主编，制作了Techmino的配音",
        detail=CQ.img(Config.extraData.imgPath.."pay_flore.png"),
        link="space.bilibili.com/1223403016",
    },
    {
        word="T283;283;模电;模电283;Electric;Electric283;Modian;Modian283",
        text="T283.模电，上过最强大脑，擅长20G和隐形，在Techmino中有出镜",
        link="space.bilibili.com/17583394",
    },
    {
        word="T0325;T325;幻灭;汉化;io汉化;io翻译;io中文",
        text="T0325.幻灭，制作了TETR.IO汉化插件",
        link="插件安装教程 b23.tv/BV1wBJB68EYq\nspace.bilibili.com/8933681",
    },
    {
        word="T0812;T812;scdhh;呵呵",
        text="T0812.呵呵，写了好几个块群bot，编写了Techmino的CI、后端",
        link="space.bilibili.com/266621672",
    },
    {
        word="Z120;渣渣;120;渣渣120",
        text="Z120.渣渣120，写了块群查成绩bot，做了TETR.IO【汉化+Plus+Verge】三合一客户端，和Techmino在线词典",
        link="zhazha120.cn  26f-studio.github.io/techmino-online-dict",
    },
    {
        word="TTTT;Farter;屁;屁爷",
        text="TTTT.屁，创研究群的【写Tetr.js(屁块)的【哦还有写T-ex的【然并无人玩【【",
        link="space.bilibili.com/132966 farter.cn",
    },
    {
        word="T022;Teatube;茶叶子;茶管;茶;茶娘",
        text="T022.Teatube，前群宠，主办过中文社区方块赛事，写了块群bot，架设了Tetris Online Study研究服",
        link="space.bilibili.com/834903  space.bilibili.com/271332633  teatube.cn",
    },
    {
        word="T042;42;思竣",
        text="T042.思竣，找到了Techmino的一万个bug并记住了所在版本号，另外还有一堆铁壳only的世界纪录",
        link="space.bilibili.com/403250559",
    },
    -- {
    --     word="T872;872;Diao;nmdtql;nmdtql030",
    --     text="T872.Diao，写过一些zzzbot的胶水程序",
    -- },
    {
        word="T1069;苏云;苏云云;苏云云云;suyuna",
        text="T1069.苏云，主办过不少中文社区方块赛事和活动",
    },
    {
        word="T2910;smgjj;丧命;sanming",
        text="T2910.smgjj，主办过几次方块赛事",
        link="space.bilibili.com/82356297",
    },
    {
        word="T043;xb;xb2002b",
        text="T043.xb，主办过不少中文社区方块赛事，中文维基主要的编辑者之一",
    },
    {
        word="T6623;Aqua6623;Aquamarine6623;海兰",
        text="T6623.海兰，Aquamino的作者",
    },
    {
        word="osk",
        text="osk，创立了TETR.IO",
    },
    {
        word="Dr.ocelot;Dr ocelot;ocelot",
        text="Dr.Ocelot，制作了TETR.IO的音频，编写了QP2模式的所有音乐；Tetra Legends的作者",
    },
    {
        word="garbo;嘎波",
        text="Garbo，设计了TETR.IO的游戏玩法和世界观相关内容",
    },
    {
        word="Minus Kelvin;MinusK",
        text="Minus Kelvin，编写了Cold Clear机器人",
    },
    {
        word="奏之章;Zou Zhi Zhang",
        text="奏之章，编写了ZZZ机器人",
    },
}

local zict={entryList={}}
local function checkWords(entry)
    if entry.word:find("；") then
        LOG('warn',"Fullwidth semicolon found in entry '"..entry.title.."'")
    end
end
-- os.execute('chcp 65001')
local function loadData(data)
    for _,entry in next,data do
        checkWords(entry)
        for _,word in next,STRING.split(entry.word,";") do
            word=SimpStr(word)
            if zict[word] then
                LOG('warn',"Repeat Keyword: "..word)
            else
                zict[word]=entry
            end
        end
        ins(zict.entryList,entry)
    end
end

loadData(utils)
loadData(main)
loadData(pattern)
loadData(game)
loadData(extra_mode)
loadData(contributor)

LOG('info',"Zictionary Data Loaded, total "..#zict.entryList.." entries")

return zict
