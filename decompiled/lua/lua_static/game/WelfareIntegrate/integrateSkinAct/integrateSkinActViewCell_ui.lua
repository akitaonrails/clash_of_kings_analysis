----------------------------
-- Author: Elex
-- Date: 2020-07-06 Monday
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
local integrateSkinActViewCell_ui = class("integrateSkinActViewCell_ui")

--#ui propertys


--#function
function integrateSkinActViewCell_ui:create(owner, viewType, paramTable)
	local ret = integrateSkinActViewCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("integrateSkinShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateSkinActViewCell_ui:initLang()
end

function integrateSkinActViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateSkinActViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateSkinActViewCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return integrateSkinActViewCell_ui

