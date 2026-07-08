local TheHeavensChooseRewardCell = class("TheHeavensChooseRewardCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensChooseRewardCell.__index = TheHeavensChooseRewardCell

function TheHeavensChooseRewardCell:create(data, idx)
    local ret = TheHeavensChooseRewardCell.new()
	Drequire("game.TheHeavens.TheHeavensChooseRewardCell_ui"):create(ret)
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function TheHeavensChooseRewardCell:initView(data, idx)
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()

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
    if idx == 0 then 
		LuaScriptGuideController:getInstance():addUI("SkyExplore_Reward_item_1", touchLayer)
	end
    self:setData(data, idx)
    
    return true
end

function TheHeavensChooseRewardCell:setData(data, idx)
    self.data = data
    self.chooseIdx = data.chooseIdx
    self.level = data.level or 0
    self.canChoose = data.canChoose
    if data and data.reward then 
        local node = cc.Node:create()
        self.ui.m_iconNode:addChild(node)
        local itemData = {}
        itemData.itemId = data.reward.itemid
        itemData.num = math.floor(atoi(data.reward.num))
        itemData.type = 0 --道具
        itemData.txtBg = self.canChoose
        local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
        self.ui.m_iconNode:addChild(itemNumLabel)
        itemNumLabel:setAnchorPoint(1, 0.5)
        itemNumLabel:setPosition(cc.p(40,-35))
        LibaoCommonFunc.createItemInfoShow(itemData, node, 90, nil, self.canChoose and itemNumLabel or nil, nil, true)
    end
    self.ui.m_yesSpr:setVisible(self.data.isChoose == 1)

    self.ui.m_lblLock:setVisible(not self.canChoose)
    self.ui.m_lblLock:setString(getLang("102496", self.level))
    self.ui.m_sprLock:setVisible(not self.canChoose)
end

function TheHeavensChooseRewardCell:onEnter()
    registerScriptObserver(self, self.postClick, "TheHeavensChooseRewardCell:postClick")
end

function TheHeavensChooseRewardCell:onExit()
    unregisterScriptObserver(self, "TheHeavensChooseRewardCell:postClick")
end

function TheHeavensChooseRewardCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensChooseRewardCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
    self:onClick()
end

function TheHeavensChooseRewardCell:onClick()
    if self.data.isChoose == 1 or not self.canChoose then -- 已选和未解锁的不能选
        
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.chooseIdx), "idx")
        dict:setObject(CCString:create(self.data.config), "config")
        postNotification("MsgTheHeavensChooseRewardCell", dict)
        self.ui.m_yesSpr:setVisible(true)
    end
end

function TheHeavensChooseRewardCell:postClick(data)
    if data then
        local _index = tolua.cast(data,"CCInteger"):getValue()
        if _index == self.chooseIdx then
            self:onClick()
        end
    end
end
return TheHeavensChooseRewardCell
