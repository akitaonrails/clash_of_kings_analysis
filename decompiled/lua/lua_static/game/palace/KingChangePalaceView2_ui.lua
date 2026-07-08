----------------------------
-- Author: Elex
-- Date: 2022-06-24 Friday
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
local KingChangePalaceView2_ui = class("KingChangePalaceView2_ui")

--#ui propertys


--#function
function KingChangePalaceView2_ui:create(owner, viewType, paramTable)
	local ret = KingChangePalaceView2_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("KingChangePalaceView2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingChangePalaceView2_ui:initLang()
end

function KingChangePalaceView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingChangePalaceView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingChangePalaceView2_ui:onUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseBtnClick", pSender, event)
end

return KingChangePalaceView2_ui

