----------------------------
-- Author: Elex
-- Date: 2024-08-02 Friday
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
local AlchemyWorkShopProduceCell_ui = class("AlchemyWorkShopProduceCell_ui")

--#ui propertys


--#function
function AlchemyWorkShopProduceCell_ui:create(owner, viewType, paramTable)
	local ret = AlchemyWorkShopProduceCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AlchemyWorkShopProduceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyWorkShopProduceCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnUnlock1, "146314")
	ButtonSmoker:setText(self.m_btnClaim1, "350059")
	ButtonSmoker:setText(self.m_btnSelect1, "4250101")
	ButtonSmoker:setText(self.m_btnGet1, "101313")
	ButtonSmoker:setText(self.m_btnUnlock2, "146314")
	ButtonSmoker:setText(self.m_btnClaim2, "350059")
	ButtonSmoker:setText(self.m_btnSelect2, "4250101")
	ButtonSmoker:setText(self.m_btnGet2, "101313")
end

function AlchemyWorkShopProduceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyWorkShopProduceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyWorkShopProduceCell_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlock", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickClaim(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClaim", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlock", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickClaim(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClaim", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function AlchemyWorkShopProduceCell_ui:onClickReceive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReceive", pSender, event)
end

return AlchemyWorkShopProduceCell_ui

