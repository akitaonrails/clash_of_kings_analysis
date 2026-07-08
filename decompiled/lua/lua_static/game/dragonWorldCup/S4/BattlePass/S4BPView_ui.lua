----------------------------
-- Author: Elex
-- Date: 2021-06-21 Monday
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
local S4BPView_ui = class("S4BPView_ui")

--#ui propertys


--#function
function S4BPView_ui:create(owner, viewType, paramTable)
	local ret = S4BPView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4BattlePassView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function S4BPView_ui:initLang()
	LabelSmoker:setText(self.m_labelSeason, "52133239")
	LabelSmoker:setText(self.m_pLabelTTF67, "664009")
	LabelSmoker:setText(self.m_pLabelTTF68, "664010")
	LabelSmoker:setText(self.m_pLabelTTF69, "664011")
	LabelSmoker:setText(self.m_pLabelTTF55, "9500071")
	LabelSmoker:setText(self.m_labelTitle, "52133238")
	ButtonSmoker:setText(self.m_btnVip, "350292")
	ButtonSmoker:setText(self.m_btnTask1, "52133243")
	ButtonSmoker:setText(self.m_btnTask2, "52133244")
end

function S4BPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4BPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4BPView_ui:onClickBtnVip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip", pSender, event)
end

function S4BPView_ui:onClickBtnDown(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDown", pSender, event)
end

function S4BPView_ui:onClickBtnTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTask", pSender, event)
end

function S4BPView_ui:onClickBtnTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTask", pSender, event)
end

function S4BPView_ui:onClickBtnPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPreview", pSender, event)
end

function S4BPView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function S4BPView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewLevel", "game.WelfareIntegrate.DragonBP.DragonBPLevelCell", 1, 8, "DragonBPLevelCell")
	TableViewSmoker:createView(self, "m_tableViewTask", "game.activity.battlepass6.BattlePassTaskCell", 1, 8, "BattlePassTaskCell")
end

function S4BPView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return S4BPView_ui

