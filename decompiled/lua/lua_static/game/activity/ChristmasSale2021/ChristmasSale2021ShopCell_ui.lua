----------------------------
-- Author: Elex
-- Date: 2021-12-06 Monday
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
local ChristmasSale2021ShopCell_ui = class("ChristmasSale2021ShopCell_ui")

--#ui propertys


--#function
function ChristmasSale2021ShopCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSale2021ShopCell_ui.new()
	CustomUtility:LoadUi("ChristmasSale2021ShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSale2021ShopCell_ui:initLang()
end

function ChristmasSale2021ShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSale2021ShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSale2021ShopCell_ui:onClickBtnExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExchange", pSender, event)
end

function ChristmasSale2021ShopCell_ui:onClickBtnExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExchange", pSender, event)
end

function ChristmasSale2021ShopCell_ui:onClickBtnExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExchange", pSender, event)
end

function ChristmasSale2021ShopCell_ui:onClickBtnExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExchange", pSender, event)
end

return ChristmasSale2021ShopCell_ui

