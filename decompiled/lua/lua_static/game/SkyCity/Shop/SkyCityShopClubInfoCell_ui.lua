----------------------------
-- Author: Elex
-- Date: 2024-08-16 Friday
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
local SkyCityShopClubInfoCell_ui = class("SkyCityShopClubInfoCell_ui")

--#ui propertys


--#function
function SkyCityShopClubInfoCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubInfoCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityShopClubInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopClubInfoCell_ui:initLang()
	LabelSmoker:setText(self.m_lbNext, "52802140")
end

function SkyCityShopClubInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopClubInfoCell_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

return SkyCityShopClubInfoCell_ui

