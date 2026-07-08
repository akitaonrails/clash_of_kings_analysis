----------------------------
-- Author: Elex
-- Date: 2025-09-10 Wednesday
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
local DragonInfoView_New_ui = class("DragonInfoView_New_ui")

--#ui propertys


--#function
function DragonInfoView_New_ui:create(owner, viewType, paramTable)
	local ret = DragonInfoView_New_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("DragonInfoView_New.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonInfoView_New_ui:initLang()
	LabelSmoker:setText(self.m_ListTitle, "164820")
	LabelSmoker:setText(self.m_skillAllTIps, "164604")
	LabelSmoker:setText(self.m_ResLabel, "139099")
	LabelSmoker:setText(self.m_goldNameLabel, "107518")
	LabelSmoker:setText(self.m_isEnoughLabel, "167162")
	ButtonSmoker:setText(self.m_getMoreRes, "164950")
	ButtonSmoker:setText(self.m_getMoreBtn, "164950")
end

function DragonInfoView_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonInfoView_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonInfoView_New_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function DragonInfoView_New_ui:onClickGetRes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetRes", pSender, event)
end

function DragonInfoView_New_ui:onClickMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMore", pSender, event)
end

function DragonInfoView_New_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

return DragonInfoView_New_ui

