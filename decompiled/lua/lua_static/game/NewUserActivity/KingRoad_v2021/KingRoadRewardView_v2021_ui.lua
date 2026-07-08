----------------------------
-- Author: Elex
-- Date: 2021-09-14 Tuesday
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
local KingRoadRewardView_v2021_ui = class("KingRoadRewardView_v2021_ui")

--#ui propertys


--#function
function KingRoadRewardView_v2021_ui:create(owner, viewType, paramTable)
	local ret = KingRoadRewardView_v2021_ui.new()
	CustomUtility:LoadUi("KingRoadRewardView_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingRoadRewardView_v2021_ui:initLang()
end

function KingRoadRewardView_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRoadRewardView_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingRoadRewardView_v2021_ui:onOKButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOKButtonClick", pSender, event)
end

function KingRoadRewardView_v2021_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return KingRoadRewardView_v2021_ui

