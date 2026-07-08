----------------------------
-- Author: Elex
-- Date: 2024-06-07 Friday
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
local SkyCityOrnamentDecomposeView_ui = class("SkyCityOrnamentDecomposeView_ui")

--#ui propertys


--#function
function SkyCityOrnamentDecomposeView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentDecomposeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityOrnamentDecomposeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentDecomposeView_ui:initLang()
end

function SkyCityOrnamentDecomposeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentDecomposeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentDecomposeView_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

return SkyCityOrnamentDecomposeView_ui

