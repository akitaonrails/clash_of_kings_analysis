----------------------------
-- Author: Elex
-- Date: 2024-07-17 Wednesday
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
local SBFArmsShopView_ui = class("SBFArmsShopView_ui")

--#ui propertys


--#function
function SBFArmsShopView_ui:create(owner, viewType, paramTable)
	local ret = SBFArmsShopView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("SBFArmsShopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFArmsShopView_ui:initLang()
end

function SBFArmsShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFArmsShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFArmsShopView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFArmsShopView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFArmsShopView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return SBFArmsShopView_ui

