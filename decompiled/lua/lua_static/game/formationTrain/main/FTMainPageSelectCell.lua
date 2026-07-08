-- @Author: yanwei
-- @Date:   2020-01-08 14:15:12
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-14 21:16:24
-- 阵法标签页选择cell
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTMainPageSelectCell = class('FTMainPageSelectCell', CCTableViewCell)

function FTMainPageSelectCell:create( ... )
	local view = FTMainPageSelectCell.new()
	CCBLoadFile('FTMainPageSelectCell', view)
	if view:initView() then
		return view
	end
end

function FTMainPageSelectCell:initView( ... )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
	return true
end

function FTMainPageSelectCell:refreshCell(info , idx, selectPage)
	self.idx = idx
	self.m_bg:setVisible(idx%2 == 1)
	self.m_lblName:setString(self.bagModel:getPageNameByIdx(idx+1,true))
	self:setSelected(selectPage == idx+1)
end

function FTMainPageSelectCell:setSelected( isSelect )
	-- 选中
	self.m_bg:setVisible(isSelect)
end

function FTMainPageSelectCell:onClickRename(  )
	-- 重命名
	local FTPageRename = Drequire('game.formationTrain.main.FTPageRename')
	local view = FTPageRename:create(self.idx+1, self.m_lblName:getString(),function ( pageIdx )
		if pageIdx == self.idx+1 then
			self.m_lblName:setString(self.bagModel:getPageNameByIdx(self.idx+1,true))
		end
	end)
	PopupViewController:addPopupView(view)
end

function FTMainPageSelectCell:cellTouched( ... )
	-- 触摸
	self:setSelected(true)
	gNotifierCenter:trigger(Events.FTMainSelectPage, self.idx+1)
end

function FTMainPageSelectCell:onEnter(  )
	
end

function FTMainPageSelectCell:onExit(  )
	
end

return FTMainPageSelectCell