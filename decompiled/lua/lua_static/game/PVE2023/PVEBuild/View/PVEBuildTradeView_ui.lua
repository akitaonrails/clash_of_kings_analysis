----------------------------
-- Author: Elex
-- Date: 2024-03-01 Friday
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
local PVEBuildTradeView_ui = class("PVEBuildTradeView_ui")

--#ui propertys


--#function
function PVEBuildTradeView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildTradeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PVEBuildTradeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildTradeView_ui:initLang()
end

function PVEBuildTradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildTradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildTradeView_ui:onClickTradeGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTradeGoods", pSender, event)
end

function PVEBuildTradeView_ui:onClickTradeEquip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTradeEquip", pSender, event)
end

return PVEBuildTradeView_ui

