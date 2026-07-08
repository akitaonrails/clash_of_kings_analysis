-- @Author: yanwei
-- @Date:   2020-06-28 16:38:12
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-05 15:36:03
--自动分解的cell
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTAutoBreakCell = class('FTAutoBreakCell', CCTableViewCell)
function FTAutoBreakCell:create(  )
	-- FTDetailPropsCell
	local view = FTAutoBreakCell.new()
	view:setAnchorPoint(ccp(0, 0))
	CCBLoadFile('FTAutoBreakCell', view)
	if view:initView() then
		return view
	end
end

function FTAutoBreakCell:initView(  )
	self.m_btnCheck:setSwallowsTouches(false)
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.m_titleAll:setString(getLang('102145'))--全选
	return true
end

function FTAutoBreakCell:refreshCell( info, idx, selects )
	self.m_info = info
	local tpe = info.tpe
	self.m_selects = selects
	self.m_nodeTitle:setVisible(false)
	self.m_nodeContent:setVisible(false)
	if tpe == 0 then
		--标题
		self.m_nodeTitle:setVisible(true)
		self.m_name:setString(info.name)
		self.m_name:setContentSize(cc.size(160, 30))
		self.m_selectSpr:setVisible(info.select == 1)
		self.m_sprArrow:setRotation(0)
		if info.open == 1 then
			self.m_sprArrow:setRotation(90)
		end
		FTIconBase:setNameColor(self.m_name, info.quality)
	elseif tpe == 1 then
		--属性描述
		self.m_nodeContent:setVisible(true)
		local effect = info.effectConfig
		self.m_name:setString(getLang(effect.dialog))
		self.m_name:setContentSize(cc.size(500, 30))
		FTIconBase:setNameColor(self.m_name, effect.quality)
	end
end

function FTAutoBreakCell:onCheckButtonClick(  )
	-- check
	local tpe = self.m_info.tpe
	if tpe == 0 then
		local quality = tonumber(self.m_info.quality)
		local s = self.m_info.select
		self.m_info.select = (s+1)%2
		self.m_selects[quality] = self.m_info.select

		self.m_selectSpr:setVisible(self.m_info.select == 1)
	end
end

function FTAutoBreakCell:onClickOpen(  )
	-- 打开折叠
	local quality = tonumber(self.m_info.quality)
		gNotifierCenter:trigger(Events.FTAutoBreakSelectOpen, quality)
end

function FTAutoBreakCell:onRefreshTitle(  )
	local tpe = self.m_info.tpe
	if tpe == 0 then
		self.m_selectSpr:setVisible(self.m_info.select == 1)
	end
end

function FTAutoBreakCell:onEnter(  )

end

function FTAutoBreakCell:onExit(  )

end

return FTAutoBreakCell