----------------------------
-- Author: Elex
-- Date: 2024-03-15 Friday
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
local DigTreasureRecordView_ui = class("DigTreasureRecordView_ui")

--#ui propertys


--#function
function DigTreasureRecordView_ui:create(owner, viewType, paramTable)
	local ret = DigTreasureRecordView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DigTreasureRecordView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DigTreasureRecordView_ui:initLang()
end

function DigTreasureRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DigTreasureRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DigTreasureRecordView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return DigTreasureRecordView_ui

