local SoldierTrainingSkillAttrView = class("SoldierTrainingSkillAttrView", function( )
	  return PopupBaseView:create()
end)

function  SoldierTrainingSkillAttrView:ctor()
    
end

function SoldierTrainingSkillAttrView:create(configId)
	local view = SoldierTrainingSkillAttrView.new()
	Drequire("game.SoldierTraining.SoldierTrainingSkillAttrView_ui"):create(view, 0)
	if view:initNode(configId) then return view end
end

function SoldierTrainingSkillAttrView:initNode(configId) 
	self.m_ctrl = require("game.SoldierTraining.SoldierTrainingController").getInstance() 
	local config = self.m_ctrl:getSkillData(configId)
	self.m_configId = configId
	self.ui.m_lbTitle:setString(getLang(config.dialog))
	self.ui.m_btnSwitch:setVisible(false)

	self.ui.m_nodeContent:setPositionY(self.ui.m_nodeContent:getPositionY()+58)
	local size = self.ui.m_tbAttr:getViewSize()
	self.ui.m_tbAttr:setViewSize(cc.size(size.width,size.height + 58))
	self.ui.m_tbAttr:setPositionY(self.ui.m_tbAttr:getPositionY() - 58)

    self:refreshUI()
	return true
end

function SoldierTrainingSkillAttrView:getAttrData()
	local data = self.m_ctrl:getSkillTypeAllData(self.m_configId)
	local array = {}
	for i,v in ipairs(data) do
		local effectDesc = {
			index = i,
			power = v.power,
			value = DataController.LuaEffectController:getEffectFormatStr(v.effect, v.effectValue)
		}
		table.insert(array, effectDesc)
	end
	return array
end

function SoldierTrainingSkillAttrView:refreshUI(tag)
	local data = self:getAttrData()
	self.ui:setTableViewDataSource("m_tbAttr",data)
end

function SoldierTrainingSkillAttrView:onClickClose()
	PopupViewController:call("removePopupView", self)
end

function SoldierTrainingSkillAttrView:onEnter( )
    
end

function SoldierTrainingSkillAttrView:onExit( )
end

return SoldierTrainingSkillAttrView
