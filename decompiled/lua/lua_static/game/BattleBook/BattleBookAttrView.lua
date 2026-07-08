--战技书 属性view
local BattleBookConst = require("game.BattleBook.BattleBookConst")
local BattleBookAttrView = class("BattleBookAttrView", function( )
	  return PopupBaseView:create()
end)

function  BattleBookAttrView:ctor()
    
end

function BattleBookAttrView:create(baseConfig,tag)
	local view = BattleBookAttrView.new()
	Drequire("game.BattleBook.BattleBookAttrView_ui"):create(view, 0)
	if view:initNode(baseConfig,tag) then return view end
end

function BattleBookAttrView:initNode(baseConfig,tag) 
	self.ui.m_lbTitle:setString(getLang(baseConfig.name))
	
	self.baseConfig = baseConfig

	self.curTag = tag or 1
	self.config =  BattleBookCtl.getInstance():getConfig()
	self.isAdvanceSkill = baseConfig.skillType == BattleBookConst.SKILLTYPE.UPGRADE
	self.ui.m_btnSwitch:setVisible(self.isAdvanceSkill)
	self.ui.m_title3:setVisible(not self.isAdvanceSkill)
	if not self.isAdvanceSkill then
		self:setAttrName()
		self.ui.m_nodeContent:setPositionY(self.ui.m_nodeContent:getPositionY()+58)
		local size = self.ui.m_tbAttr:getViewSize()
		self.ui.m_tbAttr:setViewSize(cc.size(size.width,size.height + 58))
		self.ui.m_tbAttr:setPositionY(self.ui.m_tbAttr:getPositionY() - 58)
	else
		for i=1,2 do
			self.ui["m_btn"..i]:setEnabled(i ~= self.curTag)
		end
	end
    self:refreshUI(self.curTag)
	return true
end

function BattleBookAttrView:setAttrName()
	local upConfigs = self.config:getUpConfigsByBaseId(self.baseConfig.id)
	local effectDesc = self.config:getEffectConfig(upConfigs[1])
	self.ui.m_lbTitle:setString(effectDesc.dialog)
end
function BattleBookAttrView:onClickBtn(pSender, event)
	local tag = pSender:getTag()
	if tag == self.curTag then
		return
	end
     for i=1,2 do
		self.ui["m_btn"..i]:setEnabled(i ~= tag)
	 end
	 self:refreshUI(tag)
	 self.curTag = tag
end
function BattleBookAttrView:getAttrData(tag)
	
	if not self.data then
		self.data = {}
	end
	if self.data[tag] then
		return self.data[tag]
	end
	self.data[tag] = {}
	local upConfigs = self.config:getUpConfigsByBaseId(self.baseConfig.id)
	local wearType 
	if self.isAdvanceSkill then
		wearType = tag
	end
	for i,v in ipairs(upConfigs) do
		local effectDesc = self.config:getEffectConfig(v,wearType)
		effectDesc.type = BattleBookConst.ATTRCELL.BALL
		effectDesc.level = v.level
		effectDesc.power =  v.power or ""
		if  self.isAdvanceSkill then
			effectDesc.isAdvanceSkill = true
		end
		table.insert(self.data[tag],effectDesc)
	end
	return self.data[tag]
end
function BattleBookAttrView:refreshUI(tag)
	local data = self:getAttrData(tag)
	self.ui:setTableViewDataSource("m_tbAttr",data)
end
function BattleBookAttrView:onClickClose()
	PopupViewController:call("removePopupView", self)
end
function BattleBookAttrView:onEnter( )
    self:setTitleName(getLang("684116"))
end
function BattleBookAttrView:onExit( )
end
return BattleBookAttrView
