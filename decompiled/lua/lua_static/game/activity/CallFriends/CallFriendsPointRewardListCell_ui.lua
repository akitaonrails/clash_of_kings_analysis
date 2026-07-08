----------------------------
-- Author: Elex
-- Date: 2019-02-19 Tuesday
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
local CallFriendsPointRewardListCell_ui = class("CallFriendsPointRewardListCell_ui")

--#ui propertys


--#function
function CallFriendsPointRewardListCell_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsPointRewardListCell_ui.new()
	CustomUtility:LoadUi("CallFriendsPointRewardListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CallFriendsPointRewardListCell_ui:initLang()
end

function CallFriendsPointRewardListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsPointRewardListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CallFriendsPointRewardListCell_ui

