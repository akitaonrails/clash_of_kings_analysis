----------------------------
-- Author: Elex
-- Date: 2022-07-12 Tuesday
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
local KingdomMilepostView_ui = class("KingdomMilepostView_ui")

--#ui propertys


--#function
function KingdomMilepostView_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomMilepostView_ui:initLang()
end

function KingdomMilepostView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function KingdomMilepostView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

return KingdomMilepostView_ui

