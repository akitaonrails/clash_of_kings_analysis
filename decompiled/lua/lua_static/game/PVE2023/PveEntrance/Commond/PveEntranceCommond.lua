---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE入口 命令类
---------------------------------------------------------------------------------------------
local PveEntranceCommond = class("PveEntranceCommond")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceCommond:ctor()
    self.pveEntranceMgr = PveEntranceMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- tryReqXmlRewardData -- 处理局外奖励数据
---------------------------------------------------------------------------------------------
function PveEntranceCommond:tryReqXmlRewardData(data)
    local rewardList = {}
    if data and data.tasks then
        for _,v in ipairs(data.tasks) do
            if v.reward then
                table.insert(rewardList, v.reward)
            end
        end
    end
    utils.tryReqMuiltReward(rewardList)
end
---------------------------------------------------------------------------------------------
-- reqData -- 获取页面数据
---------------------------------------------------------------------------------------------
-- NULL(0,"空状态"),
-- SIGNUP(1, "报名"), 
-- ACTIVITY(2, "活动期"), 
-- REWARD(3, "发奖"),
---------------------------------------------------------------------------------------------
-- 协议返参： 
--          名称	                类型	        注释
--          status	                int	            阶段 对应最上面的定义
--          startTime	            long	        阶段的开始时间戳
--          endTime	                long	        阶段的结束时间戳
--          armyNumMin	            long	        限制的士兵数量
--          armyNum	                long	        玩家当前士兵数量
--          basePowerMin	        long	        限制的基础战斗力
--          basePower	            long	        玩家当前基础战斗力
--          playerNumLimit	        int	            人数上限
--          nowPlayer	            int	            当前人数
--          isInRankAndNotInvalid	boolean	        活动期玩家是否有进入的资格 即在榜内并且未过期
--          isJoin	                boolean	        玩家是否已经进入过pve服
--          signUpTime	            long	        开启报名的时间戳 非报名阶段为0
--          convertId	            String	        选择的祝福id 没选就是空字符串
--          convertScore	        long	        祝福值 没选默认多少就是多少
--          convertPower            long            战力值 没选默认多少就是多少
--          convertArr	            array	        祝福的信息
--          以下是 convertArr 里的信息：	…	…
--              id	                String	        祝福id
--              score	            long	        分
--              convertPower        long            战力
--              scoreSFS            object          属性值  攻防血-1，2，3
--          tasks	                array	        任务信息
--          以下是 tasks 里的信息	…	…
--              id	                String	        任务id
--              targetNum	        int	            目标值
--              progress	        int	            进度
--              reward	            String	        奖励
--              taskDialog	        String	        任务dialog
--              isReceive	        boolean	        是否领过奖励
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqData()
    utils.requestServer('crosspve.data', nil, nil, function ( tbl )
        self:parseData(tbl)
        gNotifierCenter:trigger(PveEntranceEvents.ON_ENTRANCE_DATA_BACK, tbl)
	end )
end
---------------------------------------------------------------------------------------------
-- parseData -- 解析数据
---------------------------------------------------------------------------------------------
function PveEntranceCommond:parseData(data)
    local convertArr = data.convertArr
    local convertData = {}
    local heroList = HeroManager:getHeroInfo()
    local uuidTbl = DragonController:call("getDragonTotalUuid")
    local allObtainDragon = {}
    for _,v in ipairs(uuidTbl) do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", v)
        if dragonInfo ~= nil then
            local baseId = dragonInfo:call("getBaseId")
            allObtainDragon[baseId] = dragonInfo
        end
    end
    for _,v in ipairs(convertArr) do
        local convertConfig = self.pveEntranceMgr:getEntranceQuery():getConverConfig(v.id)
        v.subData = convertConfig.subData
        v.mainData = convertConfig.mainData
        v.funData = { obtain = false }
        if convertConfig.subData.type == '1' then
            v.funData = heroList[convertConfig.subData.para0]
        elseif convertConfig.subData.type == '2' then
            local baseId = convertConfig.subData.para0
            local dragonInfo = allObtainDragon[baseId]
            if dragonInfo then
                local headPic = dragonInfo:call("getHeadPic")
                local nameArr = string.split(headPic,".")
                v.funData.headPic = nameArr[1] .. "_new.png"
                v.funData.obtain = true
                v.funData.baseId = baseId
                v.funData.name = dragonInfo:call("getName")
                v.funData.dragonInfo = dragonInfo
            end
        end
    end
    self:tryReqXmlRewardData(data)
    self.pveEntranceMgr:getEntranceModel():setData(data)
    self.pveEntranceMgr:tryAddRefreshTimer(data)
end
---------------------------------------------------------------------------------------------
-- reqRankFirstData -- 获取排行榜首页数据
---------------------------------------------------------------------------------------------
-- 协议返参： 
--          rank	            array	    当前页数据 到头了就是不够数量 或者 大小为0
--          selfRank	        int	        排名 -1 就是没有进榜
--          pageSize	        int	        每页展示的条数
--          以下是rank的内容：	…	…
--                  id	            String	    玩家uid
--                  score	        long	    战力
--                  rank	        int	        排名
--                  join	        boolean	    是否进入过pve服
--                  u_info	        object	    玩家头像名字等信息 跟其他排行榜一样 
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqRankFirstData()
    utils.requestServer('crosspve.rankInfo', nil, nil, function ( tbl )
        local model = self.pveEntranceMgr:getEntranceModel()
        model:setMyRankData(atoi(tbl.selfRank))
        model:setShowJoinFlag(atoi(tbl.showJoinFlag))
        model:setTotalPageNum(atoi(tbl.totalPageNum))
        self:parseRankData(0, tbl.rank)
        gNotifierCenter:trigger(PveEntranceEvents.ON_ENTRANCE_RANK_DATA_BACK, tbl)
	end )
end
---------------------------------------------------------------------------------------------
-- reqRankData -- 获取排行榜某页数据
---------------------------------------------------------------------------------------------
-- 协议入参：
--          page	            int	        页数 从 0 开始 第一页
---------------------------------------------------------------------------------------------
-- 协议返参： 
--          rank	            array	    当前页数据 到头了就是不够数量 或者 大小为0
--          以下是rank的内容：	…	…
--                  id	            String	    玩家uid
--                  score	        long	    战力
--                  rank	        int	        排名
--                  join	        boolean	    是否进入过pve服
--                  u_info	        object	    玩家头像名字等信息 跟其他排行榜一样 
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqRankData(req_page)
    utils.requestServer('crosspve.rankPage', { 
    {"page",CCInteger:create(tonumber(req_page))},
    }, nil, function ( tbl )
        self:parseRankData(tbl.infoDic.page, tbl.rank)
        gNotifierCenter:trigger(PveEntranceEvents.ON_ENTRANCE_RANK_DATA_BACK, tbl)
	end )
end
---------------------------------------------------------------------------------------------
-- parseRankData -- 解析排行数据
---------------------------------------------------------------------------------------------
function PveEntranceCommond:parseRankData(page, data)
    local model = self.pveEntranceMgr:getEntranceModel()
    model:setRankPageData(page, data)
end
---------------------------------------------------------------------------------------------
-- cleanRankData -- 清理数据模型缓存
---------------------------------------------------------------------------------------------
function PveEntranceCommond:cleanRankData( )
    local model = self.pveEntranceMgr:getEntranceModel()
    model:resetData()
end
---------------------------------------------------------------------------------------------
-- reqSelectConvert -- 选英雄、龙，作用于祝福值
---------------------------------------------------------------------------------------------
-- 协议入参：
--          convertId	            String	        转换的id
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqSelectConvert(convertId)
    utils.requestServer('crosspve.selectConvert', { 
    {"convertId",CCString:create(convertId)},
    }, nil, function ( tbl )
        -- 52630619=已修改，祝福值已更新
        LuaController:flyHint("", "", getLang("52630619"))
        -- 重置下数据
        self:reqData()
        gNotifierCenter:trigger(PveEntranceEvents.ON_ENTRANCE_SELECT_CONVERT_BACK, tbl)
	end )
end
---------------------------------------------------------------------------------------------
-- reqSignup -- 报名pve活动
---------------------------------------------------------------------------------------------
-- 协议返参：
--          signState	            boolean	        是否报成功 不成功会有errorcode 这个值只会是true
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqSignup()
    utils.requestServer('crosspve.signup', nil, nil, function ( tbl )
        if tbl.signState == '1' then
            self:reqData()
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525362"))
        end
        gNotifierCenter:trigger(PveEntranceEvents.ON_ENTRANCE_SIGNUP_BACK, tbl)
	end )
end
---------------------------------------------------------------------------------------------
-- reqEnter -- 进pve战场
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqEnterPve()
    utils.requestServer('crosspve.enter', nil, nil, function ( tbl, params )
        -- GameController:call("removeWaitInterface")
        SceneController:call("setChangeSceneType", BattleChangeType.PVE2023)
        GameController:call("crossServerHandler", params, true)
        CCSafeNotificationCenter:postNotification("removeAllHint")
        SceneController:call("clearShowBG")
	end )
end
---------------------------------------------------------------------------------------------
-- reqExit -- 出pve战场
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqExitPve()
    utils.requestServer('crosspve.exit', nil, nil, function ( tbl, params )
        GameController:call("removeWaitInterface")
        SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
        GameController:call("crossServerHandler", params, true)
        CCSafeNotificationCenter:postNotification("removeAllHint")
        SceneController:call("clearShowBG")
	end )
end
---------------------------------------------------------------------------------------------
-- reqSeasonTaskReceive -- 赛季任务领奖
---------------------------------------------------------------------------------------------
-- 协议入参：
--          id	            String	        任务id
---------------------------------------------------------------------------------------------
function PveEntranceCommond:reqSeasonTaskReceive(task_id)
    utils.requestServer('crosspve.seasonTaskReceive', { 
    {"id",CCString:create(task_id)},
    }, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        -- 重置下数据
        self:reqData()
        gNotifierCenter:trigger(PveEntranceEvents.ON_ENTRANCE_TASK_RECEIVE_REWARD_BACK, tbl)
	end )
end
return PveEntranceCommond