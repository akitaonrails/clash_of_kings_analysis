VipTreasureBoxLuaView = VipTreasureBoxLuaView or {}
ccb["VipTreasureBoxLuaView"] = VipTreasureBoxLuaView

require "game.generalTreasureBox.VipTreasureBoxController"
require "game.generalTreasureBox.GeneralTreasureBoxController"

VipTreasureBoxShareView = class("VipTreasureBoxShareView",
    function()
        return PopupBaseView:create()
    end
)
VipTreasureBoxShareView.__index = VipTreasureBoxShareView

function VipTreasureBoxShareView:create(dict)

	local view = VipTreasureBoxShareView.new()
	if view:initView(dict) == false then
		return false
	end

	PopupViewController:addPopupView(view, false)
  	return true
end

function VipTreasureBoxShareView:initView(dict)
	if self:init(true, 0) == false then
    	return false	
	end
	self.info = dict["content"]
	-- local isInAlliance =GlobalData:comFunc("getPlayerInfo", 0):comFunc("isInAlliance",0):getValue()
	-- print("VipTreasureBoxShareView:isInAlliance:"..tostring(isInAlliance))

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
	m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/VipTreasureBoxShareView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		return false
	end
	local realSize = cc.Director:getInstance():getIFWinSize()
	if m_bIsPad then
		screenSize = CCSize(realSize.width/2.4, realSize.height/2.4)
		nodeccb:setScale(2.4)
  		nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
  		nodeccb:setAnchorPoint(0.5, 0.5)
	else
		screenSize = CCSize(realSize.width, realSize.height)
  		nodeccb:setPosition(0, (realSize.height-852)*0.5)
  		nodeccb:setAnchorPoint(0.5, 0.5)
	end
	self:setContentSize(realSize)

  	self:addChild(nodeccb)
	local turnNodeSize = self.m_nodeReward:getContentSize()
	-- 添加奖励node
	local rewardNodeLua = require("lua_static.game.generalTreasureBox.VipTreasureBoxNode")
	dump(rewardNodeLua)
	--itemListStr = "209861X1X1|209631X1X0|209680X1X1|209639X1X1|200414X1X0|200416X1X0|200604X1X0|210104X1X0|210377X1X1|210374X1X0|210376X1X0|210375X1X0"
	-- local rewardNode = rewardNodeLua:create({type = 1, })--itemListStr = tostring(self.info)
	local rewardNode = rewardNodeLua:create({type = 2, itemListStr = tostring(self.info)})
	self.m_nodeReward:addChild(rewardNode)
	rewardNode:setVisible(true)
	rewardNode:setPosition(cc.p(turnNodeSize.width*0.5, turnNodeSize.height))
	self.m_nodeReward:setVisible(true)
	self.m_rewardNode = rewardNode
	if m_bIsPad then
		-- self.m_nodeReward:setScale(0.65)
		-- rewardNode:setScale(2.4)
	end
	self.m_titleTTF:setString(getLang("111121"))
  	self.plateState = 0
	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        -- touchif:setTouchEnabled(true)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        touchif:registerScriptTouchHandler(onTouch)
    end

    return true
end

function VipTreasureBoxShareView:onEnter()
end

function VipTreasureBoxShareView:onExit()
end

function VipTreasureBoxShareView:onCostClick()

end

function VipTreasureBoxShareView:onTouchBegan(x, y)
	if touchInside(self.m_touchNode, x, y)==false then
		return true
	end
	return false
end
function VipTreasureBoxShareView:onTouchMoved(x, y)

end

function VipTreasureBoxShareView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y)==false then
		PopupViewController:comFunc("removeLastPopupView", 0)
	end
end





