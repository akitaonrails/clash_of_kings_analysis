----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local OneKeyBuffMainCell_ui = class("OneKeyBuffMainCell_ui")

--#ui propertys


--#function
function OneKeyBuffMainCell_ui:create(owner, viewType, paramTable)
	local ret = OneKeyBuffMainCell_ui.new()
	CustomUtility:LoadUi("OneKeyBuffMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function OneKeyBuffMainCell_ui:initLang()
end

function OneKeyBuffMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneKeyBuffMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneKeyBuffMainCell_ui:onSetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSetClick", pSender, event)
end

function OneKeyBuffMainCell_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function OneKeyBuffMainCell_ui:onClickRename(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRename", pSender, event)
end

function OneKeyBuffMainCell_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_buff", "game.OneKeyBuff.OneKeyBuffShowCell", 0, 6, "OneKeyBuffShowCell")
	TableViewSmoker:createView(self, "tbl_buff2", "game.OneKeyBuff.OneKeyBuffShowCell", 0, 6, "OneKeyBuffShowCell")
end

function OneKeyBuffMainCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OneKeyBuffMainCell_ui

