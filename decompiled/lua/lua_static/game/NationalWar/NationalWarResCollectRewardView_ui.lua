----------------------------
-- Author: Elex
-- Date: 2019-07-09 Tuesday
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
local NationalWarResCollectRewardView_ui = class("NationalWarResCollectRewardView_ui")

--#ui propertys


--#function
function NationalWarResCollectRewardView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarResCollectRewardView_ui.new()
	CustomUtility:LoadUi("NationalWarResCollectRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarResCollectRewardView_ui:initLang()
end

function NationalWarResCollectRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarResCollectRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarResCollectRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return NationalWarResCollectRewardView_ui

