----------------------------
-- Author: Elex
-- Date: 2023-09-20 Wednesday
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
local HeiqishiMainView_ui = class("HeiqishiMainView_ui")

--#ui propertys


--#function
function HeiqishiMainView_ui:create(owner, viewType, paramTable)
	local ret = HeiqishiMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeiqishiMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeiqishiMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52666506")
	ButtonSmoker:setText(self.m_pageBtn1, "108537")
	ButtonSmoker:setText(self.m_pageBtn2, "150289")
end

function HeiqishiMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeiqishiMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeiqishiMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function HeiqishiMainView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function HeiqishiMainView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

return HeiqishiMainView_ui

