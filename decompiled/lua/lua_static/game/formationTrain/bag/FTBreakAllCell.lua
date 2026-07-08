-- @Author: haoyanwei
-- @Date:   2020-02-13 15:13:26
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-27 14:31:25
--全部分解的的cell
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTBreakAllCell = class('FTBreakAllCell', cc.Node)

function FTBreakAllCell:create( state,quality,num,callback )
	local node = FTBreakAllCell.new()
	node:setAnchorPoint(ccp(0.5, 1))
	CCBLoadFile('FTBreakAllCell', node)
	node:initView(state,quality,num,callback)
	return node
end

function FTBreakAllCell:initView(state,quality,num,callback)
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.m_state = state --是否选中
    self.m_quality = tonumber(quality) --品质
    self.m_num = num--数量
    self.m_callback = callback
    self:createRichContent()
    self:freshState()
end

function FTBreakAllCell:createRichContent(  )
	-- 富文本
	self.m_lbl:setString('')
	local color = FTIconBase:getColorFFByQuality(self.m_quality)
	local colorDialog = getLang(FTIconBase:getColorsDialogByQuality(self.m_quality))
	local content = table.concat({'<s 22><c 7E8A90FF>',getLang('9711902'), '<c', color, '>', colorDialog, '<c 7E8A90FF>',getLang('9711896',self.m_num)}, '')
	richText = IFHyperlinkText:call("create", content, cc.size(400,0), true)
	richText:setAnchorPoint(ccp(0, 0.5))
	self.m_lbl:getParent():addChild(richText)
	richText:setPosition(self.m_lbl:getPosition())
end

function FTBreakAllCell:freshState( ... )
	-- 刷新状态
	self.m_sprCheck:setVisible(self.m_state)
end

function FTBreakAllCell:onClickCheck( ... )
	-- 选中
	self.m_state = not self.m_state
	self:freshState()
	if self.m_callback then
		self.m_callback(self.m_quality, self.m_state)
	end
end

function FTBreakAllCell:onEnter( ... )
	-- body
end

function FTBreakAllCell:onExit( ... )
	-- body
end

return FTBreakAllCell