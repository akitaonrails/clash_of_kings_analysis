----------------------------
-- Author: Elex
-- Date: 2025-04-08 Tuesday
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
local NCCircusView_ui = class("NCCircusView_ui")

--#ui propertys


--#function
function NCCircusView_ui:create(owner, viewType, paramTable)
	local ret = NCCircusView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("NCCircusView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCCircusView_ui:initLang()
	ButtonSmoker:setText(self.m_btnRefresh, "681766")
	ButtonSmoker:setText(self.m_btnBuy, "6000025")
end

function NCCircusView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCCircusView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCCircusView_ui:onRateHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRateHelp", pSender, event)
end

function NCCircusView_ui:onControlButton148(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton148", pSender, event)
end

function NCCircusView_ui:onClickBtnRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefresh", pSender, event)
end

function NCCircusView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

return NCCircusView_ui

