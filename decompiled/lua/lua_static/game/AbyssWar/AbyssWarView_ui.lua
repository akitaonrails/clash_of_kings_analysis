----------------------------
-- Author: Elex
-- Date: 2025-12-19 Friday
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
local AbyssWarView_ui = class("AbyssWarView_ui")

--#ui propertys


--#function
function AbyssWarView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52793087")
	LabelSmoker:setText(self.m_RankName, "52793129")
	LabelSmoker:setText(self.m_ShopName, "52793130")
end

function AbyssWarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarView_ui:onControlButton6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton6", pSender, event)
end

function AbyssWarView_ui:onMPointListView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMPointListView", pSender, event)
end

function AbyssWarView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function AbyssWarView_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

function AbyssWarView_ui:onBtnRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRank", pSender, event)
end

function AbyssWarView_ui:onBtnShop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnShop", pSender, event)
end

return AbyssWarView_ui

