----------------------------
-- Author: Elex
-- Date: 2024-01-10 Wednesday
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
local FestivalLanternSuccess_ui = class("FestivalLanternSuccess_ui")

--#ui propertys


--#function
function FestivalLanternSuccess_ui:create(owner, viewType, paramTable)
	local ret = FestivalLanternSuccess_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalLanternSuccess.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalLanternSuccess_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "169846")
	LabelSmoker:setText(self.m_lbTitle3, "52665568")
end

function FestivalLanternSuccess_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalLanternSuccess_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalLanternSuccess_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

return FestivalLanternSuccess_ui

