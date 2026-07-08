----------------------------
-- Author: Elex
-- Date: 2019-02-26 Tuesday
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
local CallFriendsRewardCell_ui = class("CallFriendsRewardCell_ui")

--#ui propertys


--#function
function CallFriendsRewardCell_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsRewardCell_ui.new()
	CustomUtility:LoadUi("CallFriendsRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CallFriendsRewardCell_ui:initLang()
end

function CallFriendsRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CallFriendsRewardCell_ui

