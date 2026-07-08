----------------------------
-- Author: Elex
-- Date: 2017-08-21 Monday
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
local PlayerSearchView_ui = class("PlayerSearchView_ui")

--#ui propertys


--#function
function PlayerSearchView_ui:create(owner, viewType)
	local ret = PlayerSearchView_ui.new()
	CustomUtility:LoadUi("PlayerSearchView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlayerSearchView_ui:initLang()
end

function PlayerSearchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlayerSearchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PlayerSearchView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return PlayerSearchView_ui

