-- 任务块
local OLegendChapterTaskCell = class("OLegendChapterTaskCell",
    function()
        return cc.Layer:create()
    end
)
OLegendChapterTaskCell.__index = OLegendChapterTaskCell
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OLegendChapterTaskCell:create(data, idx)
    local ret = OLegendChapterTaskCell.new()
	Drequire("game.OutlandLegend.task.OLegendChapterTaskCell_ui"):create(ret)
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function OLegendChapterTaskCell:initView(data, idx)
    self.mapModule = OL_MapController:getMapModule()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    if idx == 0 then
        LuaScriptGuideController:getInstance():addUI("OldKing_Task_Favorite_Btn", self.ui.m_collectBtn)
    end
    return true
end

function OLegendChapterTaskCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    self.showType = data.showType

    self.ui.m_titleNode:setVisible(self.showType == 0)
    self.ui.m_cellNode:setVisible(self.showType == 1)
    self.ui.m_rewardNode:setVisible(self.showType == 2)
    self.ui.m_chapterNode:setVisible(self.showType == 3)
    if self.showType == 0 then  --任务块标题
        self.ui.m_lblName:setString(getLang(self.data.title))
    elseif self.showType == 1 then -- 子任务行
        for index = 1, 2 do
            local subData = self.data.list[index]
            local showSub = not table.isNilOrEmpty(subData)
            self.ui["m_taskNode"..index]:setVisible(showSub)
            if showSub then
                local subDataCfg = subData.cfg
                local taskIconNode = self.ui["m_taskIcon"..index]
                taskIconNode:removeAllChildren()
                CCCommonUtilsForLua:setSpriteMaxSize(self.ui["m_taskKuang"..index], 68, true)
                self.ui["m_taskKuang"..index]:setVisible(true)
                local spr = CCLoadSprite:createSprite(subDataCfg.icon .. ".png")
                CCCommonUtilsForLua:setSpriteMaxSize(spr, 60, true)
                local iconNode = self:setMaskIcon(spr)
                taskIconNode:addChild(iconNode)
                local subProData = subData.subProData or {}
                local subState = subProData and subProData.state or "0"
                self.ui["m_taskOk"..index]:setVisible(subState=="1")
                local text = _lang_4(subDataCfg.desc,subDataCfg.num,getLang(subDataCfg.para1),getLang(subDataCfg.para2),getLang(subDataCfg.para3),getLang(subDataCfg.para4)) 
                local proDesc = string.format("(%d/%d)",math.min(atoi(subProData.process), atoi(subDataCfg.num)),atoi(subDataCfg.num))
                text = text .. proDesc
                self.ui["m_lbTask"..index]:setString(text)

                local viewSize = self.ui.m_lbTask1:getContentSize()
                local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 16, cc.size(viewSize.width,0))
                local isOverlen = desLabel:getContentSize().height > viewSize.height
                if isOverlen then
                    local descMar = self.ui["m_lbTaskMar"..index]:getChildByTag(1)
                    if not descMar then
                        descMar = cc.Marquee:createFull("", {x=0, y=0, width=viewSize.width, height=viewSize.height}, 16, 10, cc.MARQUEE_STYLE_UP, cc.c3b(212,212,212), cc.VERTICAL_TEXT_ALIGNMENT_TOP, "Helvetica")
                        descMar:setTag(1)
                        self.ui["m_lbTaskMar"..index]:addChild(descMar)
                    end
                    descMar:setString(text)
                end
                self.ui["m_lbTask"..index]:setVisible(not isOverlen)
                self.ui["m_lbTaskMar"..index]:setVisible(isOverlen)
            end
        end
    elseif self.showType == 2 then -- 奖励
        self.rewardId = data.reward
        self:checkRewardId()
    elseif self.showType == 3 then -- banner
        self:refreshBanner()
    end
end

function OLegendChapterTaskCell:setMaskIcon(sp)
    local stencilNode = cc.DrawNode:create()
	stencilNode:drawSolidCircle(ccp(0,0),30,0,50,ccc3(255,255,255))
    local clip = ClipWithShapeNode:call("create")
    clip:call("setStencil", stencilNode)
    clip:addChild(sp)
    clip:call("setAlphaThreshold", 0.05)
    clip:call("setInverted", false)
    return clip
end

function OLegendChapterTaskCell:checkRewardId()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function OLegendChapterTaskCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        v.isBling = self.data.receives == "1"
        v.blingScale = 1.05
        self.m_rewards[#self.m_rewards + 1] = v
    end	

    self.ui.m_layerReward:removeAllChildren()
    local width = #self.m_rewards * 95
    local rewardBgWidth = #self.m_rewards * 100
    if width > 535 then
        rewardBgWidth,width = 535,535
    end

    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    80,100,0.8,{cc.c3b(255, 255, 255),18},-2})
    if self.data.receives == "2" then
        local childTable = tn:getChildren()
        for i = 1,#childTable do
            local childTableB = childTable[i]:getChildren()
            for k = 1,#childTableB do
                if childTableB[k] then
                    if childTableB[k].m_sprNode then
                        self:setGray(childTableB[k].m_sprNode )
                    end
                    local yesSpr = CCLoadSprite:call("createSprite", "green_yes.png")
                    childTableB[k]:addChild(yesSpr,1)
                end
            end
        end
    end
    self.ui.m_layerReward:addChild(tn)
    local height = self.ui.m_rewardBg:getContentSize().height
    self.ui.m_layerReward:setContentSize(cc.size(width,height))
    self.ui.m_rewardBg:setContentSize(cc.size(rewardBgWidth,height))
end

function OLegendChapterTaskCell:setGray(node)
    local spritebg =node:getChildByTag(GOODS_BG_TAG)
    local spriteicon =node:getChildByTag(GOODS_ICON_TAG)
    if spritebg then
        CCCommonUtilsForLua:call("setSpriteGray", spritebg, true)
    end
    if spriteicon then
        CCCommonUtilsForLua:call("setSpriteGray", spriteicon, true)
    end
end

function OLegendChapterTaskCell:refreshBanner()
    local data = self.data.data
    self.ui.m_lbName:setString(getLang(data.name or ""))
	self.ui.m_lbDesc:setString(getLang(data.desc))
	-- banner
	local bannerFrame = CCLoadSprite:call("getSF", data.image .. ".png")
	if bannerFrame then
		self.ui.m_bannerSpr:setSpriteFrame(bannerFrame)
	end
	local showGoLevel = not string.isNilOrEmpty(data.level_id)
	self.ui.m_goLevelNode:setVisible(showGoLevel)
	self.ui.m_btnGo:setEnabled(showGoLevel)
	if showGoLevel then
		local arr = string.split(data.level_id, ";")
		local mapData = self.mapModule:getMapPointConfigById(arr[1])
		local iconStr = mapData and mapData.area_icon..".png" or ""
		local iconFrame = CCLoadSprite:call("getSF", iconStr)
		if iconFrame then
			self.ui.m_taskIcon:setSpriteFrame(iconFrame)
		end
		CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_taskIcon, 103, true)
	end
    self:refreshCollect(self.data.curGroupData)
end

function OLegendChapterTaskCell:onCollectClicked()
	gNotifierCenter:trigger("outlandLegend_TaskClickCollect")
end

function OLegendChapterTaskCell:onClickGo()
    local data = self.data.data
    local arr = string.split(data.level_id, ";")
	if #arr < 2 then
		gNotifierCenter:trigger("outlandLegend_TaskGotoMapPoint",arr[1])
		return
	end
	local view = Drequire("game.OutlandLegend.task.OLegendChapterTaskGoView"):create(data.level_id)
    PopupViewController:addPopupView(view)
end

function OLegendChapterTaskCell:refreshCollect(tbl)
	local isCollect = tbl.collect == "1"
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_collectBtnSpr, true)
	self.ui.m_collectBtnSpr:setVisible(not isCollect)
	self.ui.m_collectedBtnSpr:setVisible(isCollect)
end

function OLegendChapterTaskCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_rewardBg, x, y) 
    and self.showType == 2 then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function OLegendChapterTaskCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
    if self.data.receives == "1" then 
        OL_ChapterController:reqGetTaskBlockReward(self.data.id)
    end
end

function OLegendChapterTaskCell:onEnter() 
	gNotifierCenter:listen("outlandLegend_TaskGroupCollectChange", self.refreshCollect, self)
end

function OLegendChapterTaskCell:onExit()
	gNotifierCenter:ignore("outlandLegend_TaskGroupCollectChange", self.refreshCollect, self)
end

return OLegendChapterTaskCell
