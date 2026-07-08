----------------------------
-- Author: Elex
-- Date: 2024-06-03 Monday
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
local BlindBoxRankView_ui = class("BlindBoxRankView_ui")

--#ui propertys


--#function
function BlindBoxRankView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BlindBoxRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BlindBoxRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "108100")
	LabelSmoker:setText(self.m_lb1, "175215")
	LabelSmoker:setText(self.m_lb2, "112127")
	LabelSmoker:setText(self.m_lb3, "9461764")
	LabelSmoker:setText(self.m_lb4, "221292")
	ButtonSmoker:setText(self.m_btn2, "9461766")
	ButtonSmoker:setText(self.m_btn1, "9461765")
end

function BlindBoxRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxRankView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BlindBoxRankView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function BlindBoxRankView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function BlindBoxRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.BlindBox.BlindBoxRankCell", 1, 10, "BlindBoxRankCell")
end

function BlindBoxRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BlindBoxRankView_ui

