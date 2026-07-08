-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能列表 全部分解Cell

local DragonSkillResolveAllCell = class('DragonSkillResolveAllCell', cc.Node)

function DragonSkillResolveAllCell:ctor(state,quality,num,callback)
	utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillResolveAllCell.ccbi",0,viewSize,true,
    {'onClickCheck'})
    self:initView(state,quality,num,callback)
end

function DragonSkillResolveAllCell:initView(state,quality,num,callback)
    self.m_state = state --是否选中
    self.m_quality = tonumber(quality) --品质
    self.m_num = num--数量
    self.m_callback = callback
    self:createRichContent()
    self:freshState()
end

function DragonSkillResolveAllCell:createRichContent(  )
	-- 富文本
	self.ui.m_lbl:setString('')
	local color = self:getColorByQuality(self.m_quality)
	local colorDialog = getLang(self:getDialogByQuality(self.m_quality))
	local content = table.concat({'<s 22><c 7E8A90FF>',getLang('52512367'), '<c', color, '>', colorDialog, '<c 7E8A90FF>',getLang('52512368',self.m_num)}, '')
	richText = IFHyperlinkText:call("create", content, cc.size(400,0), true)
	richText:setAnchorPoint(ccp(0, 0.5))
	self.ui.m_lbl:getParent():addChild(richText)
	richText:setPosition(self.ui.m_lbl:getPosition())
end
function DragonSkillResolveAllCell:getColorByQuality(quality)
	if quality <= 6 then
		return getHexRgbaByQuality(quality)
	else
		--金色
		return "ffeb1eff"
	end
end
function DragonSkillResolveAllCell:getDialogByQuality(quality)
	if quality <= 6 then
		return getColorDialogByQuality(quality)
	else
		local dialog = {"52512322","52512662","52512876"}--夜穹,玉琼,旋穹
		return dialog[quality - 6] 
	end

end
function DragonSkillResolveAllCell:freshState( ... )
	-- 刷新状态
	self.ui.m_sprCheck:setVisible(self.m_state)
end

function DragonSkillResolveAllCell:onClickCheck( ... )
	-- 选中
	self.m_state = not self.m_state
	self:freshState()
	if self.m_callback then
		self.m_callback(self.m_quality, self.m_state)
	end
end

return DragonSkillResolveAllCell