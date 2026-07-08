----------------------------
-- Author: Elex
-- Date: 2025-02-11 Tuesday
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
local BattlePassView_ui = class("BattlePassView_ui")

--#ui propertys


--#function
function BattlePassView_ui:create(owner, viewType, paramTable)
	local ret = BattlePassView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BattlePassView_ui:initLang()
	LabelSmoker:setText(self.m_labelBoxDesc, "664007")
	LabelSmoker:setText(self.m_pLabelTTF60, "660041")
	LabelSmoker:setText(self.m_labelSeason2, "350237")
	LabelSmoker:setText(self.m_pLabelTTF67, "664009")
	LabelSmoker:setText(self.m_pLabelTTF68, "664010")
	LabelSmoker:setText(self.m_pLabelTTF69, "664011")
	LabelSmoker:setText(self.m_pLabelTTF55, "9500071")
	LabelSmoker:setText(self.m_labelTitle, "350236")
	ButtonSmoker:setText(self.m_btnVip, "350292")
	ButtonSmoker:setText(self.m_btnTask1, "167543")
	ButtonSmoker:setText(self.m_btnTask2, "550086")
end

function BattlePassView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassView_ui:onClickBtnOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOpen", pSender, event)
end

function BattlePassView_ui:onClickBtnVip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip", pSender, event)
end

function BattlePassView_ui:onClickBtnDown(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDown", pSender, event)
end

function BattlePassView_ui:onClickBtnTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTask", pSender, event)
end

function BattlePassView_ui:onClickBtnTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTask", pSender, event)
end

function BattlePassView_ui:onClickBtnPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPreview", pSender, event)
end

function BattlePassView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function BattlePassView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewLevel", "game.activity.battlepass6.BattlePassLevelCell", 1, 8, "BattlePassLevelCell")
	TableViewSmoker:createView(self, "m_tableViewTask", "game.activity.battlepass6.BattlePassTaskCell", 1, 8, "BattlePassTaskCell")
end

function BattlePassView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BattlePassView_ui

