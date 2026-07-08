----------------------------
-- Author: Elex
-- Date: 2020-12-30 Wednesday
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
local TenKingdomsMainView_ui = class("TenKingdomsMainView_ui")

--#ui propertys


--#function
function TenKingdomsMainView_ui:create(owner, viewType, paramTable)
	local ret = TenKingdomsMainView_ui.new()
	CustomUtility:LoadUi("TenKingdomsMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TenKingdomsMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52095503")
	ButtonSmoker:setText(self.m_pageBtn1, "52095504")
	ButtonSmoker:setText(self.m_pageBtn2, "52095505")
	ButtonSmoker:setText(self.m_pageBtn3, "52095506")
end

function TenKingdomsMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TenKingdomsMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TenKingdomsMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TenKingdomsMainView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function TenKingdomsMainView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function TenKingdomsMainView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

return TenKingdomsMainView_ui

