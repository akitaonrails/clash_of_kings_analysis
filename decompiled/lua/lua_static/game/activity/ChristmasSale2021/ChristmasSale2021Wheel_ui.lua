----------------------------
-- Author: Elex
-- Date: 2022-11-09 Wednesday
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
local ChristmasSale2021Wheel_ui = class("ChristmasSale2021Wheel_ui")

--#ui propertys


--#function
function ChristmasSale2021Wheel_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSale2021Wheel_ui.new()
	CustomUtility:LoadUi("ChristmasSale2021Wheel.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSale2021Wheel_ui:initLang()
	MarqueeSmoker:setText(self.m_lb111, "9461768")
end

function ChristmasSale2021Wheel_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSale2021Wheel_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSale2021Wheel_ui:onOneTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneTimeClick", pSender, event)
end

function ChristmasSale2021Wheel_ui:onTenTimeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTenTimeClick", pSender, event)
end

function ChristmasSale2021Wheel_ui:onPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPreviewClick", pSender, event)
end

return ChristmasSale2021Wheel_ui

