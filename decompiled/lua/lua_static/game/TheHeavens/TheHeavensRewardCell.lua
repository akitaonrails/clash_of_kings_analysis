local TheHeavensRewardCell = class("TheHeavensRewardCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensRewardCell.__index = TheHeavensRewardCell

function TheHeavensRewardCell:create(info, idx, iconSize, parentView)
    local ret = TheHeavensRewardCell.new()
	Drequire("game.TheHeavens.TheHeavensRewardCell_ui"):create(ret)
	if ret:initView(info, idx, iconSize,parentView) then
		return ret
    end
    return nil
end

function TheHeavensRewardCell:initView(info, idx, iconSize, parentView)
    self.parentView = parentView
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    if self.thCtrl:isUIV2NewOpen() and (self.parentView and self.parentView.selectedTab ~= nil) and idx == 0 then 
        LuaScriptGuideController:getInstance():addUI("SkyExplore_Reward_1", touchLayer)
    end
    self:setData(info, idx, iconSize)
    return true
end

function TheHeavensRewardCell:setData(info, idx, iconSize)
    iconSize = iconSize or 75
    self.chooseIdx = idx + 1
    self.info = info
    self.canChoose = false 
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_sprPlus:setVisible(false)
    local itemBuff = self.thCtrl.addItemBuff
    if self.thCtrl:isUIV2NewOpen() then
        local rewardBuff = info and info.rewardBuff or 0
        itemBuff = rewardBuff
    end
    if info and not table.isNilOrEmpty(info.reward) then 
        self.canChoose = self.thCtrl.exploreStatus == 0 or self.thCtrl:isUIV2NewOpen()
        local node = cc.Node:create()  
        self.ui.m_iconNode:addChild(node)
        local itemData = {}
        itemData.type = 0 --道具
        itemData.itemId = info.reward.itemid
        itemData.num = math.floor(atoi(info.reward.num)*itemBuff)
        itemData.txtBg = true
        LibaoCommonFunc.createItemInfoShow(itemData, node, iconSize, nil, nil, nil, true)

        if CCCommonUtilsForLua:isFunOpenByKey("sky_lower_limit") then
            local itemNumLabelMax = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
            self.ui.m_iconNode:addChild(itemNumLabelMax)
            itemNumLabelMax:setAnchorPoint(1, 0.5)
            itemNumLabelMax:setPosition(cc.p(38,-28))
            itemNumLabelMax:setString(string.format( "Max:%s",itemData.num))
            self.ui.m_iconNode:addChild(itemNumLabelMax)
            
            local itemNumLabelMin = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
            self.ui.m_iconNode:addChild(itemNumLabelMin)
            itemNumLabelMin:setAnchorPoint(1, 0.5)
            itemNumLabelMin:setPosition(cc.p(38,-8))
            local numMin = math.floor(atoi(info.reward.numMin) * itemBuff)
            itemNumLabelMin:setString(string.format( "Min:%s",numMin))
            self.ui.m_iconNode:addChild(itemNumLabelMin)
        else
            local itemNumLabelMax = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
            self.ui.m_iconNode:addChild(itemNumLabelMax)
            itemNumLabelMax:setAnchorPoint(1, 0.5)
            itemNumLabelMax:setPosition(cc.p(36,-26))
            itemNumLabelMax:setString(string.format( "x%s",itemData.num))
            self.ui.m_iconNode:addChild(itemNumLabelMax)
        end
    elseif info and not table.isNilOrEmpty(info.value) then
        self.canChoose = false
        LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconNode, iconSize, nil, nil, nil, true)
        local num =info.value.num or 0
        if info.showNumType == 1 then 
            local toolInfo = ToolController:call("getToolInfoForLua", atoi(info.value.itemId))
            local count = toolInfo and toolInfo:call("getCNT") or 0
            local clolor1 = count >=num and "<c ffffffff>" or "<c f3000fff>"--1edc04ff
            local text = "<s 16>"..clolor1..count.."<c ffffffff>/"..num
            local itemNumLabel = IFHyperlinkText:call("create", text, cc.size(300,0))
            local itemNumLabelMax = cc.Label:createWithSystemFont(string.format("%d/%d", count, num), "Helvetica", 16, cc.size(0.0,0))
            local lbSize = itemNumLabelMax:getContentSize()
            itemNumLabel:setAnchorPoint(ccp(1, 0.5))
            itemNumLabel:setPosition(cc.p(335-lbSize.width,-26))
            self.ui.m_iconNode:addChild(itemNumLabel)
        elseif info.showNumType == 2 then 
            local itemNumLabelMax = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
            self.ui.m_iconNode:addChild(itemNumLabelMax)
            itemNumLabelMax:setAnchorPoint(ccp(1, 0.5))
            itemNumLabelMax:setPosition(cc.p(36,-26))
            itemNumLabelMax:setString(string.format( "x%s",num))
            self.ui.m_iconNode:addChild(itemNumLabelMax)
        end
    else
        self.ui.m_sprPlus:setVisible(true)
        self.canChoose = (atoi(info.lv)<=atoi(info.nowLv) and self.thCtrl.exploreStatus == 0) or self.thCtrl:isUIV2NewOpen()
        self.ui.m_lblName:setVisible(atoi(info.lv) > atoi(info.nowLv))
        self.ui.m_lblName:setString(getLang("683848", info.lv))
    end
end

function TheHeavensRewardCell:onEnter()
    registerScriptObserver(self, self.postClick, "TheHeavensRewardCell:postClick")
end

function TheHeavensRewardCell:onExit()
    unregisterScriptObserver(self, "TheHeavensRewardCell:postClick")
end

function TheHeavensRewardCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_sprBg, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensRewardCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
    self:onClick()
end

function TheHeavensRewardCell:onClick()
    if self.parentView and self.parentView.selectedTab ~= 1 then return end
    if self.thCtrl:isUIV2NewOpen() then
        if atoi(self.info.lv)>atoi(self.info.nowLv) then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52691124", self.info.lv), 3, 0, true)
            return
        end
    end
    
    if self.canChoose then 
        if self.thCtrl.exploreStatus ~= 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52691125"), 3, 0, true)
            return
        end
        local params = {chooseIdx = self.chooseIdx, nowLv = self.info.nowLv}
        local view = Drequire("game.TheHeavens.TheHeavensChooseRewardView"):create(params)
        PopupViewController:addPopupView(view)
    end
end

function TheHeavensRewardCell:postClick(data)
    if data then
        local _index = tolua.cast(data,"CCInteger"):getValue()
        if _index == self.chooseIdx then
            self:onClick()
        end
    end
end

return TheHeavensRewardCell