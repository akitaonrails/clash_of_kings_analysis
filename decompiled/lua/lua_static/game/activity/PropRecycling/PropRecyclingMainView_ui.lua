----------------------------
-- Author: Elex
-- Date: 2025-06-10 Tuesday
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
local PropRecyclingMainView_ui = class("PropRecyclingMainView_ui")

--#ui propertys


--#function
function PropRecyclingMainView_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecyclingMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingMainView_ui:initLang()
end

function PropRecyclingMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingMainView_ui:onOrnamentBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOrnamentBtnClick", pSender, event)
end

function PropRecyclingMainView_ui:onGoodsBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoodsBtnClick", pSender, event)
end

return PropRecyclingMainView_ui

