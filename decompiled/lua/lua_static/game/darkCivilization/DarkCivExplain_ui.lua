----------------------------
-- Author: Elex
-- Date: 2019-12-06 Friday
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
local DarkCivExplain_ui = class("DarkCivExplain_ui")

--#ui propertys


--#function
function DarkCivExplain_ui:create(owner, viewType, paramTable)
	local ret = DarkCivExplain_ui.new()
	CustomUtility:LoadUi("DarkCivExplain.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DarkCivExplain_ui:initLang()
	LabelSmoker:setText(self.m_tagLabel, "140072")
end

function DarkCivExplain_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivExplain_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DarkCivExplain_ui

