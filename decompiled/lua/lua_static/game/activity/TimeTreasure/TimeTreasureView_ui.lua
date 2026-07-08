-- @Author: tangwen
-- @Date:   2019-06-03 15:59:06
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-18 11:59:11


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
local TimeTreasureView_ui = class("TimeTreasureView_ui")

--#ui propertys


--#function
function TimeTreasureView_ui:create(owner, viewType, paramTable)
	local ret = TimeTreasureView_ui.new()
	CustomUtility:LoadUi("TimeTreasureView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function TimeTreasureView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TimeTreasureView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TimeTreasureView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function TimeTreasureView_ui:onPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPreviewClick", pSender, event)
end

function TimeTreasureView_ui:onEnergyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEnergyClick", pSender, event)
end

function TimeTreasureView_ui:onRestClick11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRestClick11", pSender, event)
end

function TimeTreasureView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function TimeTreasureView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

return TimeTreasureView_ui

