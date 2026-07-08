----------------------------
-- Author: Elex
-- Date: 2018-03-01 Thursday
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
local FeedBackRewardView_ui = class("FeedBackRewardView_ui")

--#ui propertys


--#function
function FeedBackRewardView_ui:create(owner, viewType)
	local ret = FeedBackRewardView_ui.new()
	CustomUtility:LoadUi("FeedBackRewardView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FeedBackRewardView_ui:initLang()
end

function FeedBackRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FeedBackRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FeedBackRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return FeedBackRewardView_ui

