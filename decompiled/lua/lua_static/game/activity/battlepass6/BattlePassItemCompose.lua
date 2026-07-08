--一battlepass道具合成界面
--
local BattlePassItemCompose = class("BattlePassItemCompose", function( )
	  return PopupBaseView:create()
end)
function BattlePassItemCompose:ctor(itemId, ccbi)
    self.itemId = itemId   
end

function BattlePassItemCompose:create(itemId, ccbi)
	ccbi = ccbi or "BattlePassItemCompose"
	local view = BattlePassItemCompose.new(itemId)
	Drequire("game.activity.battlepass6.BattlePassItemCompose_ui"):create(view, 0)
	
	if view:initNode() then return view end
end

function BattlePassItemCompose:initNode( )
    registerTouchHandler(self)	  

	self.controller = require("game.activity.battlepass6.BattlePassController").getInstance()
	self.targetId = CCCommonUtilsForLua:call("getPropById",self.itemId, "para1")
	
	self.useCount = tonumber(CCCommonUtilsForLua:call("getPropById",self.itemId, "para3"))
	self.goldRate = tonumber(CCCommonUtilsForLua:call("getPropById",self.itemId, "gold")) 
	self.ui.m_lbTitle:setString(getLang(CCCommonUtilsForLua:call("getPropById",self.targetId, "name"))..getLang("119028"))
    self.selectNode = Drequire("game.FestivalActivities.SixAnniversary.FestivalActBatchSelectNode"):create({maxNum = self:getComposeMaxNum() ,minNum = 0,curNum = self:getComposeMaxNum(), changeVCallback = function (num)
        self:refreshBtn(num)
    end
  })
  
	if self.selectNode then
		self.ui.m_nodeSelectNode:addChild(self.selectNode)
	end

	--创建item
	local itemData = {itemId = self.targetId, type = 0}
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeTargetItem, 76, nil, nil, nil, true)
	self.ui.m_nodeTargetItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
	 itemData = {itemId = self.itemId, type = 0 }
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeItem, 76, nil, nil, nil, true)

    self:refreshUI()
    return true
end
function BattlePassItemCompose:getComposeMaxNum()
	local count = getToolCount( self.itemId)
	if count ==  0 then return 0 end
	local useCount = self.useCount
	
	--不够一个用金币补齐
	local isUseGold = count % useCount ~= 0
	local max = isUseGold == false and count/useCount or  math.ceil(count/useCount)
    return max,isUseGold
end
function BattlePassItemCompose:refreshUI(ref)
	if self.itemId  == nil or self.itemId  == "" then return end
	if  ref and ref:getCString() ~= self.itemId  then
		return 
	end
    local count = getToolCount(self.itemId)
	self.ui.m_lbNum:setString(count.."/"..self.useCount)
	self.ui.m_lbNum:setColor(count >= self.useCount and cc.c3b(255,255,255) or cc.c3b(255,0,0))
	
	self.ui.m_lbTargetNum:setString(getToolCount(self.targetId))
	if self.selectNode then
		self.selectNode:refreshData({maxNum = self:getComposeMaxNum(),curNum = self:getComposeMaxNum()})
	end

	self:refreshBtn()
end
function BattlePassItemCompose:refreshBtn(num)
	local max,isUseGold = self:getComposeMaxNum()
	
	if num then
		if num < max then
			isUseGold = false
		end
		max = num
	end
	self.ui.m_btnCompose:setEnabled(max > 0)
	self.ui.m_btnGoldNode:setVisible(isUseGold)
	self.ui.m_lbBtn:setVisible(not isUseGold)
	if isUseGold then
		local left = self.useCount - getToolCount( self.itemId) % self.useCount
		local gold = self.goldRate * left
		self.isGoldEnough = gold <= 	GlobalDataCtr.getPlayerGold()
		self.ui.m_goldTxt:setString(gold )
		self.ui.m_goldTxt:setColor(self.isGoldEnough and cc.c3b(255,255,0) or cc.c3b(255,0,0) )
	end
    
end
function BattlePassItemCompose:onClickComposeBtn()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self.ui.m_btnCompose:setEnabled(false)
	if self.selectNode then
		local now = self.selectNode:getCurNum()
		local isuseGold = now * self.useCount > getToolCount( self.itemId)
		if isuseGold and not self.isGoldEnough then
			YesNoDialog:call("gotoPayTips")
            return
		end
       self.controller:reqCompose(self.itemId,now,self.targetId,isuseGold)
    end
end

function BattlePassItemCompose:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function BattlePassItemCompose:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		PopupViewController:call("removePopupView", self)
	end
end

function BattlePassItemCompose:onEnter( ... )
	-- body	
	registerScriptObserver(self, self.refreshUI, 'msg_refreash_tool_data')   
end
function BattlePassItemCompose:onExit( ... )
	-- body
	 registerScriptObserver(self, 'msg_refreash_tool_data')
end

function BattlePassItemCompose:onClickClose( ... )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
   	PopupViewController:call("removePopupView", self)
end

return BattlePassItemCompose