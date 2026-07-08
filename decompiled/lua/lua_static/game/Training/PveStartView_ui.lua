----------------------------
-- Author: Elex
-- Date: 2018-01-29 11:48:24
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
local PveStartView_ui = class("PveStartView_ui")

--#ui propertys


--#function
function PveStartView_ui:create(owner, viewType)
	local ret = PveStartView_ui.new()
	CustomUtility:LoadUi("HeroPveStartView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveStartView_ui:initLang()
end

function PveStartView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveStartView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveStartView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function PveStartView_ui:onClickClean(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClean", pSender, event)
end

return PveStartView_ui

