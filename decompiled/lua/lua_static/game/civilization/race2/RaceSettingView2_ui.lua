----------------------------
-- Author: Elex
-- Date: 2022-02-18 Friday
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
local RaceSettingView2_ui = class("RaceSettingView2_ui")

--#ui propertys


--#function
function RaceSettingView2_ui:create(owner, viewType, paramTable)
	local ret = RaceSettingView2_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(204, true)
	CustomUtility:DoRes(505, true)
	CustomUtility:DoRes(518, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RaceSettingView2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RaceSettingView2_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF41, "10000226")
	LabelSmoker:setText(self.m_pLabelTTF82, "5530004")
	LabelSmoker:setText(self.m_pLabelTTF81, "5530006")
	LabelSmoker:setText(self.m_pLabelTTF79, "5530005")
	LabelSmoker:setText(self.m_pLabelTTF80, "5530137")
	LabelSmoker:setText(self.m_pLabelTTF821, "670427")
	LabelSmoker:setText(self.m_noLabel, "102515")
end

function RaceSettingView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RaceSettingView2_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function RaceSettingView2_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function RaceSettingView2_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.civilization.race2.RaceSettingCell2", 0, 4, "RaceSettingCell2")
end

function RaceSettingView2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RaceSettingView2_ui

