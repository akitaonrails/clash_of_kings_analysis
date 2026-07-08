----------------------------
-- Author: Elex
-- Date: 2019-02-20 Wednesday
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
local VoidBattlefieldPublishView_ui = class("VoidBattlefieldPublishView_ui")

--#ui propertys


--#function
function VoidBattlefieldPublishView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldPublishView_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldPublishView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldPublishView_ui:initLang()
	ButtonSmoker:setText(self.m_btnPublish, "confirm")
end

function VoidBattlefieldPublishView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldPublishView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldPublishView_ui:onClickPublish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPublish", pSender, event)
end

function VoidBattlefieldPublishView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return VoidBattlefieldPublishView_ui

