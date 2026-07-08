----------------------------
-- Author: Elex
-- Date: 2019-06-13 Thursday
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
local KingdomTransNodeIcons_ui = class("KingdomTransNodeIcons_ui")

--#ui propertys


--#function
function KingdomTransNodeIcons_ui:create(owner, viewType, paramTable)
	local ret = KingdomTransNodeIcons_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesNodeIcons.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomTransNodeIcons_ui:initLang()
end

function KingdomTransNodeIcons_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomTransNodeIcons_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomTransNodeIcons_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function KingdomTransNodeIcons_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

return KingdomTransNodeIcons_ui

