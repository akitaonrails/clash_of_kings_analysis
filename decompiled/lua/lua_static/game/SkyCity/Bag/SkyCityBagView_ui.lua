----------------------------
-- Author: Elex
-- Date: 2024-04-17 Wednesday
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
local SkyCityBagView_ui = class("SkyCityBagView_ui")

--#ui propertys


--#function
function SkyCityBagView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityBagView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityBagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityBagView_ui:initLang()
end

function SkyCityBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityBagView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function SkyCityBagView_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

return SkyCityBagView_ui

