-- 集结打怪 - 主界面
local GatherMonsterActView = class("GatherMonsterActView", function()
    return PopupBaseView:create()
end)

local GatherMonsterActController = require("game.GatherMonsterAct.GatherMonsterActController").getInstance()

local KILL_PROGRESS_TOTAL_LENGTH = 502

function GatherMonsterActView:create(activityId, viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "GatherMonsterAct")

    local view = GatherMonsterActView.new()
    Drequire("game.GatherMonsterAct.GatherMonsterActView_ui"):create(view, 1, viewSize)
    if view:initView(activityId) == false then
        return nil
    end
    return view
end

function GatherMonsterActView:onEnter()
    -- 注册事件监听
    self.m_timer = self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime()
    end, 1, false)

    registerScriptObserver(self, self.updateMonsterReward, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.refreshView, "GatherMonsterActView_refreshView")

    GatherMonsterActController:reqUIData()

    registerTouchHandler(self)
end

function GatherMonsterActView:onExit()
    -- 注销事件监听
    if self.m_timer then
        self:getScheduler():unscheduleScriptEntry(self.m_timer)
        self.m_timer = nil
    end
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "GatherMonsterActView_refreshView")
end

function GatherMonsterActView:initView(activityId)
    self.m_activityId = activityId or "57770"
    self:updateMonsterReward()
    return true
end

function GatherMonsterActView:refreshView()
    local nowTime = getTimeStamp()
    local preTime = GatherMonsterActController:getPreTime()
    local startTime = GatherMonsterActController:getStartTime()
    local isPreStage = false
    if preTime > 0 and startTime > 0 then
        isPreStage = nowTime >= preTime and nowTime < startTime
    end

    self.ui.m_preNode:setVisible(isPreStage)
    self.ui.m_proNode:setVisible(not isPreStage)

    self.m_isPreStage = isPreStage

    -- 预告期只刷新时间，开始后刷新进度和奖励节点
    if isPreStage then
        self.ui.m_preNode:setVisible(true)
        self.ui.m_proNode:setVisible(false)
        self.ui.m_timeDes:setString(getLang("53142942"))
        self:updateRewardList()
    else
        self.ui.m_preNode:setVisible(false)
        self.ui.m_proNode:setVisible(true)
        self:updateProgress()
        self:updateBoxNodes()
        self.ui.m_timeDes:setString(getLang("53142903"))
    end
    self:updateTime()
    self:updateBtn()
end

function GatherMonsterActView:updateBtn()
    local monsterPointId = GatherMonsterActController:getMonsterPointId()
    if monsterPointId == 0 then
        self.ui.m_btnNum:setVisible(true)
        self.ui.m_btnNum2:setVisible(true)
        self.ui.m_btnLabel:setVisible(true)
        self.ui.m_btnIcon:setVisible(true)

        local count = GatherMonsterActController:getSummonItemCount()
        local cost = GatherMonsterActController:getCostSummon()
        self.ui.m_btnNum:setString(tostring(count))
        self.ui.m_btnNum2:setString("/"..tostring(cost))
        self.ui.m_btnNum2:setPositionX(self.ui.m_btnNum:getPositionX() + self.ui.m_btnNum:getContentSize().width + 1)
        if count < cost then
            self.ui.m_btnNum:setColor(cc.c3b(255, 0, 0))
        else
            self.ui.m_btnNum:setColor(cc.c3b(255, 255, 255))
        end

        CCCommonUtilsForLua:setButtonTitle(self.ui.m_findBtn, "")
    else
        self.ui.m_btnNum:setVisible(false)
        self.ui.m_btnNum2:setVisible(false)
        self.ui.m_btnLabel:setVisible(false)
        self.ui.m_btnIcon:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_findBtn, getLang("53142904"))
    end
end

function GatherMonsterActView:updateRewardList()
    if self.m_scrollView then
        return
    end

	self.m_scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_rewardList:getContentSize()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setPosition(cc.p(0,0))
    self.m_scrollView:setScale(1.0)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setBounceable(true)
    self.ui.m_rewardList:addChild(self.m_scrollView)

    local list = GatherMonsterActController:getAllRewardList()

    local viewSize = self.ui.m_rewardList:getContentSize()
    local itemWidth = 120
    local width = #list * itemWidth
    local totalWidth = #list * itemWidth

    for i = 1, #list do
        local node = self:createItemNode(list[i])
        node:setPosition(cc.p(110 * (i - 1) + 10, 10))
        self.m_scrollView:addChild(node)
    end

    self.m_scrollView:setContentSize(cc.size(width, viewSize.height))
end

function GatherMonsterActView:createItemNode(itemData)
    local iconCellWidth = 100
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    -- local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    -- bg:setAnchorPoint(cc.p(0, 0))
    -- bg:setContentSize(cc.size(176, 22))
    -- local scale = iconCellWidth / bg:getContentSize().width
    -- bg:setScaleX(-scale)
    -- bg:setPosition(cc.p(nodeSize.width, 0))
    -- -- bg:setFlipX(true)
    -- baseNode:addChild(bg)
    -- local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    -- numLabel:setColor(cc.c3b(254, 255, 217))
    -- numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    -- numLabel:setAnchorPoint(cc.p(1, 0))
    -- numLabel:setTag(4)
    -- baseNode:addChild(numLabel)
    if itemData.value then
        LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 90, nil, nil, nil, true)
    else
        local itemId_Int = tonumber(itemData.itemId)
        local pic = CCCommonUtilsForLua:call("getResourceIconByType", itemId_Int)
        nameStr = CCCommonUtilsForLua:call("getResourceNameByType", itemId_Int)
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
        CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 90, true)
        iconBg:setTag(GOODS_BG_TAG)
        iconNode:addChild(iconBg)
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 90-4, true)
        iconNode:addChild(icon) 
    end
    baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(1)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)
    
    return baseNode
end

function GatherMonsterActView:updateProgress()
    -- 更新击杀进度
    local killCount = GatherMonsterActController:getKillCount()
    local maxKillCount = GatherMonsterActController:getMaxKillCount()
    local scale = killCount / maxKillCount
    if scale > 1 then scale = 1 end
    self.ui.m_proNum:setString(tostring(killCount))
    self.ui.m_proSp:setScaleX(scale)
end

function GatherMonsterActView:updateTime(dt)
    -- 更新活动时间显示
    local nowTime = getTimeStamp()
    local startTime = GatherMonsterActController:getStartTime()
    local endTime = GatherMonsterActController:getEndTime()
    local preTime = GatherMonsterActController:getPreTime()
    local leftTime = 0

    if nowTime >= preTime and nowTime < startTime then -- 预告
        self.ui.m_timeNode:setVisible(false)
        self.ui.m_timeNodePre:setVisible(true)
        leftTime = startTime - nowTime
        self.ui.m_timeLabelPre:setString(CC_SECTOA(leftTime))
    else -- 开始了
        self.ui.m_timeNode:setVisible(true)
        self.ui.m_timeNodePre:setVisible(false)
        leftTime = endTime - nowTime
        self.ui.m_timeLabel:setString(CC_SECTOA(leftTime))
        if self.m_isPreStage then -- 预告期转换到开始 刷新一下
            self:refreshView()
        end
    end
end

function GatherMonsterActView:updateBoxNodes()
    if self.m_boxes then
       for k, node in pairs(self.m_boxes) do
            node:refresh()
       end
    end

    self.m_boxes = {}
    self.ui.m_boxNode:removeAllChildren()

    local rewardMap = GatherMonsterActController:getKillRewardMap()
    local maxKillCount = GatherMonsterActController:getMaxKillCount()

    for killCount, rewardId in pairs(rewardMap) do
        local boxNode = Drequire("game.GatherMonsterAct.GatherMonsterActBoxNode"):create()
        boxNode:refresh(killCount, rewardId, self)
        boxNode:setPositionX(killCount / maxKillCount * KILL_PROGRESS_TOTAL_LENGTH)
        self.ui.m_boxNode:addChild(boxNode)
        self.m_boxes[killCount] = boxNode
    end
end

function GatherMonsterActView:updateMonsterReward()
    local monsterId = GatherMonsterActController:getMonsterId()
	local rewardStr1 = CCCommonUtilsForLua:call("getPropById", monsterId, "reward_show")
    local rewardIds = {}
    self.rewardIdData = {}
    local list = {}

	if not string.isNilOrEmpty(rewardStr1) then
		local arr = string.split(rewardStr1, "|")
		table.append(rewardIds, arr)
	end
    self.rewardIds = rewardIds

    local function sortfunc(a,b)
        local color1 = a.color
        local color2 = b.color
            if color1 ~= color2 then
            return color1 > color2
        else
            return atoi(a.value.id) > atoi(b.value.id)
        end
    end

    for j = 1, #rewardIds do
		local rewardId = rewardIds[j]
		if not string.isNilOrEmpty(rewardId) then
			local rewards1 = GlobalData:call("getCachedRewardData", rewardId)
			if not rewards1 and rewardId ~= "0" then
				table.insert(list, rewardId)
			else
				if not self.rewardIdData[j] then
					self.rewardIdData[j] = {}
					local rwdData = arrayToLuaTable(rewards1)
					for k, v in pairs(rwdData) do
						local itemId = v.value.id
						v.color = GatherMonsterActController:getItemColor(itemId, tonumber(v.type))
						self.rewardIdData[j][#self.rewardIdData[j] + 1] = v
					end
					table.sort(self.rewardIdData[j], sortfunc)
				end
			end
		end
	end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end



function GatherMonsterActView:onClickTip()
    -- 点击提示按钮
    local tbl = {}
    tbl.title = getLang("53142905")
    tbl.info = GatherMonsterActController:getActDesc()
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)
end

function GatherMonsterActView:onClickExchange()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.m_isPreStage then
	    LuaController:flyHint("", "", getLang("53142942"))
        return
    end
    local view = Drequire("game.GatherMonsterAct.GatherMonsterActExchangeView"):create()
    PopupViewController:addPopupView(view)
end

function GatherMonsterActView:onClickFind()
    if self.m_isPreStage then
	    LuaController:flyHint("", "", getLang("53142942"))
        return
    end

    local monsterPointId = GatherMonsterActController:getMonsterPointId()
    if monsterPointId == 0 then
        -- 没召唤先看道具够不够
        local count = GatherMonsterActController:getSummonItemCount()
        local itemId = GatherMonsterActController:getItemId()
        if count <= 0 then
            local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
            local view = ItemGetMethodView:create(itemId)
            PopupViewController:call("addPopupView", view)
            return
        else
            GatherMonsterActController:reqSummon()
        end
        return
    end

    PopupViewController:call("forceClearAll", true)
    WorldController:call("getInstance"):setProperty("openTargetIndex", monsterPointId)
    local point = WorldController:call("getPointByIndex", monsterPointId)
    local sceneid = SceneController:call("getCurrentSceneId")
    local scene = WorldMapView:call("instance")
    if sceneid == SCENE_ID_WORLD and scene ~= nil then
        scene:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, monsterPointId)
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function GatherMonsterActView:onClickRule()
    -- 点击规则按钮
    local monsterId = GatherMonsterActController:getMonsterId()
    local memberCount = GatherMonsterActController:getMemberCount()
    local leaderCount = GatherMonsterActController:getLeaderCount()

    local titles = CCCommonUtilsForLua:call("getPropById", monsterId, "reward_title")
    local desc = CCCommonUtilsForLua:call("getPropById", monsterId, "reward_desc")
    local basicReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k7") or 0 -- 活动怪次数

    local param = {
        title= "53142820",
        desc = desc,
        rewardIds = self.rewardIds,
        rewardIdData = self.rewardIdData,
        rateTitles = titles,
        leaderCount = leaderCount,
        memberCount = memberCount,
        basicReward = basicReward
    }

    local view = Drequire("game.CommonPopup.RewardRateView").create(param)
    PopupViewController:addPopupView(view)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function GatherMonsterActView:showTipNode(rewardId, worldPos)
    if not self.m_tipsNode then
        self.m_tipsNode = Drequire("game.GatherMonsterAct.GatherMonsterActBoxTipNode"):create()
        self.ui.m_tipNode:addChild(self.m_tipsNode)
        self.m_tipsNode:setVisible(false)
        self.m_tipPosX = self.m_tipsNode:getPositionX()
    end
    self.m_tipsNode:setData(rewardId)
    self.m_tipsNode:setVisible(not self.m_tipsNode:isVisible())

    local pos = self.ui.m_tipNode:convertToNodeSpace(worldPos)
    local arrow = self.m_tipsNode:getArrow()
    
    if pos.x > 227 then
        local disX = pos.x - 227
        self.m_tipsNode:setPositionX(self.m_tipPosX + disX)
        arrow:setPositionX(pos.x - disX)
    else
        self.m_tipsNode:setPositionX(0)
        arrow:setPositionX(pos.x)
    end
end


function GatherMonsterActView:onTouchBegan(x, y)
    return true
end

function GatherMonsterActView:onTouchEnded(x, y)
    if self.m_tipsNode then
        if isTouchInside(self.m_tipsNode:getTouchNode(), x, y) and self.m_tipsNode:isVisible() then
            return 
        end
        self.m_tipsNode:setVisible(false)
    end
end


return GatherMonsterActView
