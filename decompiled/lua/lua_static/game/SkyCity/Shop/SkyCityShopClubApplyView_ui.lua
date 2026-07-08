----------------------------
-- Author: Elex
-- Date: 2024-07-03 Wednesday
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
local SkyCityShopClubApplyView_ui = class("SkyCityShopClubApplyView_ui")

--#ui propertys


--#function
function SkyCityShopClubApplyView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubApplyView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityShopClubApplyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopClubApplyView_ui:initLang()
end

function SkyCityShopClubApplyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubApplyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopClubApplyView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SkyCityShopClubApplyView_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function SkyCityShopClubApplyView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function SkyCityShopClubApplyView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function SkyCityShopClubApplyView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return SkyCityShopClubApplyView_ui

