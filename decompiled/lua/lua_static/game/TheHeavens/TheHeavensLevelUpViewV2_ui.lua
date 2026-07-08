----------------------------
-- Author: Elex
-- Date: 2024-05-20 Monday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local TheHeavensLevelUpViewV2_ui = class("TheHeavensLevelUpViewV2_ui")

--#ui propertys


--#function
function TheHeavensLevelUpViewV2_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensLevelUpViewV2_ui.new()
	CustomUtility:DoRes(600, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TheHeavensLevelUpViewV2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TheHeavensLevelUpViewV2_ui:initLang()
	LabelSmoker:setText(self.m_lblNowLvDes, "52027121")
	LabelSmoker:setText(self.m_zdlDesc, "102163")
	LabelSmoker:setText(self.m_lblEffectDes, "52027145")
	LabelSmoker:setText(self.m_lbJiayuan, "52027163")
	LabelSmoker:setText(self.m_lbUp, "670476")
	LabelSmoker:setText(self.m_tansuo, "670090")
	LabelSmoker:setText(self.m_titleTxt, "52027120")
end

function TheHeavensLevelUpViewV2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensLevelUpViewV2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensLevelUpViewV2_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:onClickTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTask", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:onControlButton110(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton110", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:onBtnBuyGift(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyGift", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:onClickShowBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowBuff", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:onSwitch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function TheHeavensLevelUpViewV2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView2", "game.TheHeavens.TheHeavensEffectCell", 1, 5, "TheHeavensEffectCell")
end

function TheHeavensLevelUpViewV2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TheHeavensLevelUpViewV2_ui

