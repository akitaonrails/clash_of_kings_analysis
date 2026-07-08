----------------------------
-- Author: Elex
-- Date: 2021-01-22 Friday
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
local DragonBPView_ui = class("DragonBPView_ui")

--#ui propertys


--#function
function DragonBPView_ui:create(owner, viewType, paramTable)
	local ret = DragonBPView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("DragonBPView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBPView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF67, "52044977")
	LabelSmoker:setText(self.m_pLabelTTF68, "664010")
	LabelSmoker:setText(self.m_pLabelTTF69, "52044979")
	LabelSmoker:setText(self.m_pLabelTTF55, "9500071")
	ButtonSmoker:setText(self.m_btnVip, "52044981")
	ButtonSmoker:setText(self.m_btnTask1, "52044984")
	ButtonSmoker:setText(self.m_btnTask2, "52044985")
end

function DragonBPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBPView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function DragonBPView_ui:onClickBtnVip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip", pSender, event)
end

function DragonBPView_ui:onClickBtnDown(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDown", pSender, event)
end

function DragonBPView_ui:onClickBtnTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTask", pSender, event)
end

function DragonBPView_ui:onClickBtnTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTask", pSender, event)
end

function DragonBPView_ui:onClickBtnPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPreview", pSender, event)
end

function DragonBPView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewLevel", "game.WelfareIntegrate.DragonBP.DragonBPLevelCell", 1, 8, "DragonBPLevelCell")
	TableViewSmoker:createView(self, "m_tableViewTask", "game.activity.battlepass6.BattlePassTaskCell", 1, 10, "BattlePassTaskCell")
end

function DragonBPView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBPView_ui

