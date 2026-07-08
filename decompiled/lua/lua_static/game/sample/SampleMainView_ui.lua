----------------------------
-- Author: Elex
-- Date: 2017-03-24 22:10:10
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
local SampleMainView_ui = class("SampleMainView_ui")

--#ui propertys


--#function
function SampleMainView_ui:create(owner)
	local ret = SampleMainView_ui.new()
	CustomUtility:LoadUi("SampleMainView.ccbi", ret, owner, false)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initParticle()
	return ret
end

function SampleMainView_ui:initLang()
end

function SampleMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SampleMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SampleMainView_ui:onHelloClick(pSender, event)
	ButtonSmoker:openUiInWindow(self, "game.sample.SampleSubView", pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelloClick", pSender, event)
end

function SampleMainView_ui:onWorldClick(pSender, event)
	ButtonSmoker:closeUi(self, pSender, event)
	ButtonSmoker:forwardFunction(self, "onWorldClick", pSender, event)
end

function SampleMainView_ui:initParticle()
	CustomUtility:createParticle(self.m_pParticle10, "worldcloud", true)
end

return SampleMainView_ui

