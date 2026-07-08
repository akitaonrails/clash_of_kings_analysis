----------------------------
-- Author: Elex
-- Date: 2019-07-18 Thursday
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
local KingdomPortalView_ui = class("KingdomPortalView_ui")

--#ui propertys


--#function
function KingdomPortalView_ui:create(owner, viewType, paramTable)
	local ret = KingdomPortalView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomPortalView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomPortalView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF71, "650299")
	LabelSmoker:setText(self.m_openDoorLabel, "650220")
end

function KingdomPortalView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomPortalView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomPortalView_ui:onClickDoor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDoor", pSender, event)
end

return KingdomPortalView_ui

