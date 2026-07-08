----------------------------
-- Author: Elex
-- Date: 2020-09-21 Monday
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
local ReviveView_ui = class("ReviveView_ui")

--#ui propertys


--#function
function ReviveView_ui:create(owner, viewType, paramTable)
	local ret = ReviveView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ReviveLuaView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReviveView_ui:initLang()
	LabelSmoker:setText(self.m_labelReviveAll, "138292")
	LabelSmoker:setText(self.m_pLabelTTF29, "190398")
	LabelSmoker:setText(self.m_labelTitle2, "145032")
	LabelSmoker:setText(self.m_labelTitle, "114350")
	ButtonSmoker:setText(self.m_btnBless, "145021")
	ButtonSmoker:setText(self.m_btnRevive, "145013")
end

function ReviveView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReviveView_ui:onClickBtnDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDetail", pSender, event)
end

function ReviveView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function ReviveView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

function ReviveView_ui:onClickBtnBless(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBless", pSender, event)
end

function ReviveView_ui:onClickBtnReviveAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReviveAll", pSender, event)
end

function ReviveView_ui:onClickBtnAddProp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAddProp", pSender, event)
end

function ReviveView_ui:onClickBtnRevive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRevive", pSender, event)
end

function ReviveView_ui:onClickBtnRank1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRank1", pSender, event)
end

function ReviveView_ui:onClickBtnRank2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRank2", pSender, event)
end

function ReviveView_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

function ReviveView_ui:onClickDesBg(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesBg", pSender, event)
end

function ReviveView_ui:onClickTipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipBtn", pSender, event)
end

function ReviveView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function ReviveView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewSkills", "game.revive2.ReviveSkillCell", 1, 3, "ReviveSkillCell")
end

function ReviveView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReviveView_ui

