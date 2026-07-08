----------------------------
-- Author: Elex
-- Date: 2026-01-07 Wednesday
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
local SpringFestival2023BPView_ui = class("SpringFestival2023BPView_ui")

--#ui propertys


--#function
function SpringFestival2023BPView_ui:create(owner, viewType, paramTable)
	local ret = SpringFestival2023BPView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SpringFestival2023BPView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SpringFestival2023BPView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF67, "52665627")
	LabelSmoker:setText(self.m_pLabelTTF68, "52665628")
	LabelSmoker:setText(self.m_pLabelTTF69, "52665629")
	LabelSmoker:setText(self.m_lbDesc1, "52665626")
	LabelSmoker:setText(self.m_labelTitle, "350236")
end

function SpringFestival2023BPView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SpringFestival2023BPView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SpringFestival2023BPView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function SpringFestival2023BPView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function SpringFestival2023BPView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function SpringFestival2023BPView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function SpringFestival2023BPView_ui:onGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAllClick", pSender, event)
end

function SpringFestival2023BPView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewLevel", "game.SpringFestival2023.SpringFestival2023LevelCell", 1, 5, "SpringFestival2023LevelCell")
end

function SpringFestival2023BPView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SpringFestival2023BPView_ui

