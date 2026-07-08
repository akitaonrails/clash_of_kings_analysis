----------------------------
-- Author: Elex
-- Date: 2025-09-05 Friday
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
local SkyCityOrnamentInfo_ui = class("SkyCityOrnamentInfo_ui")

--#ui propertys


--#function
function SkyCityOrnamentInfo_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentInfo_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityOrnamentInfo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentInfo_ui:initLang()
end

function SkyCityOrnamentInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentInfo_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SkyCityOrnamentInfo_ui:onDecomposeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDecomposeClick", pSender, event)
end

function SkyCityOrnamentInfo_ui:onUpdateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpdateClick", pSender, event)
end

function SkyCityOrnamentInfo_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function SkyCityOrnamentInfo_ui:onLevelInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLevelInfoClick", pSender, event)
end

return SkyCityOrnamentInfo_ui

