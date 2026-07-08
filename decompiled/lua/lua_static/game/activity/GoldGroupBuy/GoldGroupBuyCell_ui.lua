----------------------------
-- Author: Elex
-- Date: 2017-08-29 19:08:32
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
local GoldGroupBuyCell_ui = class("GoldGroupBuyCell_ui")

--#ui propertys


--#function
function GoldGroupBuyCell_ui:create(owner, viewType)
	local ret = GoldGroupBuyCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("GoldGroupBuyCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldGroupBuyCell_ui:initLang()
end

function GoldGroupBuyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldGroupBuyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldGroupBuyCell_ui:onDesOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDesOkButtonClick", pSender, event)
end

return GoldGroupBuyCell_ui

