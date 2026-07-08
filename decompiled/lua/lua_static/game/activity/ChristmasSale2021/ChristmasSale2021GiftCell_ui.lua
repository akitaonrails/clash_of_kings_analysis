----------------------------
-- Author: Elex
-- Date: 2025-04-03 Thursday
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
local ChristmasSale2021GiftCell_ui = class("ChristmasSale2021GiftCell_ui")

--#ui propertys


--#function
function ChristmasSale2021GiftCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSale2021GiftCell_ui.new()
	CustomUtility:LoadUi("ChristmasSale2021GiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSale2021GiftCell_ui:initLang()
end

function ChristmasSale2021GiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSale2021GiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSale2021GiftCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function ChristmasSale2021GiftCell_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

return ChristmasSale2021GiftCell_ui

