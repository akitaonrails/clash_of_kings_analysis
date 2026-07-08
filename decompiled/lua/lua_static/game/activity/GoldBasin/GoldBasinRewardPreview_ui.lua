-- @Author: tangwen
-- @Date:   2019-06-03 15:59:06
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-01 09:47:53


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
local GoldBasinRewardPreview_ui = class("GoldBasinRewardPreview_ui")

--#ui propertys


--#function
function GoldBasinRewardPreview_ui:create(owner, viewType, paramTable)
	local ret = GoldBasinRewardPreview_ui.new()
	CustomUtility:LoadUi("GoldBasinRewardPreview.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function GoldBasinRewardPreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldBasinRewardPreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldBasinRewardPreview_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function GoldBasinRewardPreview_ui:onSwitch1Click(pSender, event)
	NodeSmoker:forwardFunction(self, "onSwitch1Click",pSender, event)
end

function GoldBasinRewardPreview_ui:onSwitch2Click(pSender, event)
	NodeSmoker:forwardFunction(self, "onSwitch2Click",pSender, event)
end

function GoldBasinRewardPreview_ui:onRateHelp(pSender, event)
	NodeSmoker:forwardFunction(self, "onRateHelp",pSender, event)
end


return GoldBasinRewardPreview_ui

