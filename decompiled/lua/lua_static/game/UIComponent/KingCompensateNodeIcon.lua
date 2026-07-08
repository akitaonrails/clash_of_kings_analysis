-- 国王援助
local KingCompensateNodeIcon = class("KingCompensateNodeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local IconWidth = 90
local IconHeight = 80
local IconOffset = 15
local KING_COMPENSATE_BATTLE = "push.battle.compensate"
local KING_COMPENSATE_CLAIM = "compensate.claim"

function KingCompensateNodeIcon.create(nodeSize, contentSize)    
    local view = KingCompensateNodeIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function KingCompensateNodeIcon:initView(nodeSize, contentSize)  --view初始化函数
    if not self:checkToAddView() then
        return false
    end

    self:setContentSize(nodeSize)
    self.m_isKingCompensateSetting = false
    -- 国王的援军
    self:createKingCompensate()

    return true
end

function KingCompensateNodeIcon:onEnter()
    registerScriptObserver(self, self.resetKingCompensate, KING_COMPENSATE_BATTLE)
    registerScriptObserver(self, self.resetKingCompensateSetting, KING_COMPENSATE_CLAIM)
end

function KingCompensateNodeIcon:onExit()
    unregisterScriptObserver(self, KING_COMPENSATE_CLAIM)
    unregisterScriptObserver(self, KING_COMPENSATE_BATTLE)
end

function KingCompensateNodeIcon:onSceneChanged()
    self:updateView()
end

function KingCompensateNodeIcon:updateView()
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        self:setVisible(false)
    else
        self:setVisible(true)
    end
    self:resetKingCompensate()
end

function KingCompensateNodeIcon:touchEvent()
    Dprint("KingCompensateNodeIcon:touchEvent")
    if CCCommonUtilsForLua:isFunOpenByKey("consume_soldier_defend") then
        COSDataController.getInstance():reqKingRwdData()
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("KingRewardPopUpView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
	LogController:sendUserBehaviorEvent("cityLeft", 1, "kingAid")
end

function KingCompensateNodeIcon:checkToAddView()
    return true
end

function KingCompensateNodeIcon:createKingCompensate()
	if not self.m_kingCompensateNode then
	    self.m_kingCompensateNode = cc.Node:create()
	    self.m_kingCompensateNode:setContentSize(cc.size(IconWidth, IconHeight))
	    self:addChild(self.m_kingCompensateNode)
    	self.m_kingCompensateNode:setPosition(cc.p(IconWidth*0.5, IconHeight*0.5));
	    self.m_kingCompensateNode:setAnchorPoint(cc.p(0.5, 0.5));

    	local baseNode = cc.Node:create()
    	self.m_kingCompensateNode:addChild(baseNode)
    	baseNode:setPosition(cc.p(IconWidth*0.5, IconHeight*0.5 - 10))

    	local rectBg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    	baseNode:addChild(rectBg)
    	local spr = CCLoadSprite:createSprite("princessIcon.png")
    	baseNode:addChild(spr)
    	spr:setScale(0.8)
    	spr:setPosition(cc.p(1, 10))

        local rt0 = cc.RotateTo:create(0.01, 0)
        local rt1 = cc.RotateBy:create(0.1, 15)
        local rt2 = cc.RotateBy:create(0.1, -30)
        local rt3 = cc.RotateBy:create(0.1, 22)
        local rt4 = cc.RotateBy:create(0.1, -14)
        local rt5 = cc.RotateBy:create(0.1, 7)
        local dt = cc.DelayTime:create(2)
        local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, dt, NULL)
        baseNode:runAction(cc.RepeatForever:create(seq))
	end

	self:resetKingCompensate()
end
function KingCompensateNodeIcon:resetKingCompensateSetting()
    self.m_isKingCompensateSetting = false
end

function KingCompensateNodeIcon:resetKingCompensate()

	if self.m_kingCompensateNode then
		self:setVisible(false)
        local t = GlobalData:call("shared")
        local s = t:getProperty("KingCompensateCount")

        if s > 0 then
            --内城首弹
            if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
                self:setVisible(true)
                -- 国王的援助 首次弹出
                local King_Reinforcement = cc.UserDefault:getInstance():getStringForKey("King_Reinforcement", "")
                if King_Reinforcement == "" then
                    cc.UserDefault:getInstance():setStringForKey("King_Reinforcement", "1")
                    cc.UserDefault:getInstance():flush()
                    local dict = CCDictionary:create()
                    dict:setObject(CCString:create("KingRewardPopUpView"), "name")
                    LuaController:call("openPopViewInLua", dict)
                end
            end
            --行军路线 + 瞭望塔信息警告 + 闪屏警报
            if ImperialSceneLuaManager.getInstance().m_kingCompensateTbl then
                dump(ImperialSceneLuaManager.getInstance().m_kingCompensateTbl )
            end
            if not self.m_isKingCompensateSetting 
                and ImperialSceneLuaManager.getInstance().m_kingCompensateTbl 
                and ImperialSceneLuaManager.getInstance().m_kingCompensateTbl.rewardTime 
                and tonumber(ImperialSceneLuaManager.getInstance().m_kingCompensateTbl.rewardTime) > GlobalData:call("getTimeStamp") * 1000 then
                self:createMarchLine()
                self.m_isKingCompensateSetting = true
            end
        end
	end
end

function KingCompensateNodeIcon:createMarchLine(  )
    -- 创建队列
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local serverId = playerInfo:getProperty("selfServerId")

    local marchInfo = {
        ["uuid"] = tostring(ThroneId),
        ["sp"] = tostring(WorldController:call("getIndexByPoint", ccp(600, 600))),
        ["dp"] = tostring(WorldController:call("getInstance"):call("getSelfCityIndex")),
        ["st"] = tostring(ImperialSceneLuaManager.getInstance().m_kingCompensateTbl.time),
        ["et"] = tostring(ImperialSceneLuaManager.getInstance().m_kingCompensateTbl.rewardTime),
        ["mType"] = tostring(MarchMethodType.MethodDeal),
        ["tType"] = tostring(WorldCityType.CityTile),
        ["oType"] = tostring(PlayerType.PlayerKing),
        ["sType"] = tostring(MarchStateType.StateMarch),
        ["o"] = getLang("110037"),-- 110037=国王 
        ["color"] = tostring(0),
        ["ouid"] = playerInfo:getProperty("uid"),
    }
    local dict = luaToDict(marchInfo)
    local arr = CCArray:create()
    arr:addObject(dict)
    WorldController:call("initMarchInfo", arr, serverId)

    --创建敌人信息
    -- "reward"     = "wood,0,3585060|stone,0,60210|iron,0,209250|food,0,2565540|goods,200208,5|goods,200204,2"
    local tradInfo = {}
    local tempArrTbl = string.split(ImperialSceneLuaManager.getInstance().m_kingCompensateTbl.reward, "|")
    for i,v in ipairs(tempArrTbl) do
        local temprewardtbl = string.split(v, ",")
        if temprewardtbl and #temprewardtbl == 3 then
            local t = -1
            local rewardshow = temprewardtbl[1]
            if (rewardshow == "wood") then
                t = RewardTypeConfig.R_WOOD
            elseif (rewardshow == "food") then
                t = RewardTypeConfig.R_FOOD
            elseif (rewardshow == "iron") then
                t = RewardTypeConfig.R_IRON
            elseif (rewardshow == "stone") then
                t = RewardTypeConfig.R_STONE
            elseif (rewardshow == "goods") then
                t = temprewardtbl[2]
            end

            local tempTbl = {
                ["t"] = tostring(t),
                ["v"] = tostring(temprewardtbl[3]),
            }
            tradInfo[i] = tempTbl
        end
    end
    local enemyInfo = {
        ["uuid"] = tostring(ThroneId),
        ["uid"] = tostring(ThroneId),
        ["arrivalTime"] = tostring(ImperialSceneLuaManager.getInstance().m_kingCompensateTbl.rewardTime),
        ["createTime"] = tostring(ImperialSceneLuaManager.getInstance().m_kingCompensateTbl.time),
        ["name"] = getLang("110037"),-- 110037=国王 
        ["xy"] = tostring(WorldController:call("getIndexByPoint", ccp(600, 600))),
        ["defXy"] = tostring(WorldController:call("getInstance"):call("getSelfCityIndex")),
        ["super"] = "0",
        ["defType"] = "1", --WorldCityType.CityTile,
        ["type"] = "3", --MarchMethodType.MethodDeal,
        ["pic"] = "g044",
        ["serverId"] = tostring(serverId),
        ["tradeRes"] = tradInfo,
    }
    local enemyDict = luaToDict(enemyInfo)
    EnemyInfoController:call("pushEnemyData", enemyDict)

    -- 警报
    CCSafeNotificationCenter:postNotification("screenAlarm_hide")
    local alartTbl = {}
    alartTbl["fadeTime"] = "1"
    alartTbl["fadeType"] = "green"
    Drequire("game.UIComponent.ScreenAlarmView"):create(alartTbl)
end

return KingCompensateNodeIcon
