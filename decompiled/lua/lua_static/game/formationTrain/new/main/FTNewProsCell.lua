-- @Author: yanwei
-- @Date: 2020-11-25 16:10:53
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-25 16:10:53
-- 阵法属性的条目
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewProsCell = class('FTNewProsCell', CCTableViewCell, FTIconBase)

function FTNewProsCell:create( maxEffect )
	-- body
	local view = FTNewProsCell.new()
	CCBLoadFile('FTNewProsCell', view)
	if view:initView(maxEffect) then
		return view
	end
end

function FTNewProsCell:initView(  )
    -- body
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
    self.configModel = self.control:getConfigModel()
	return true
end

function FTNewProsCell:refreshCell(info , idx, maxEffect)
    self.info = info
    local tpe = info.type --1固定  2随机
    --name
    local effectConfig = info.effectConfig
    local num = info.num
    local quality = self.configModel:getFTEffectQuality(info.effect, num)
    if tpe == 1 then
        quality = 1 --固定属性的颜色值为白色
        self.m_name:setString(getLang('9711928')..getLang(effectConfig.dialog))--9711928=(固定)
    elseif tpe == 2 then
        self.m_name:setString(getLang('9711929')..getLang(effectConfig.dialog))--9711929=(随机)
    end
    self:setNameColor(self.m_name, quality)
    --value
    local strValue = self.control:getValueByValueType(num, effectConfig.valuetype)
    if tpe == 2 then
        if not maxEffect or not maxEffect[info.effect] then
            strValue = strValue..'(new)'
        elseif num>=maxEffect[info.effect] then
            -- 按策划需求删除'(max)'
            -- table.insert(contents, '(max)')
        end
    end
    self.m_value:setString('+'..strValue)
	self:setNameColor(self.m_value, quality)
end

return FTNewProsCell
