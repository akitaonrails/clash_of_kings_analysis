-- @Author: yanwei
-- @Date: 2020-11-30 19:53:36
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-30 19:55:11
-- 升级界面属性cell
local FTNewLevelUpProsCell = class('FTNewLevelUpProsCell', CCTableViewCell)
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
function FTNewLevelUpProsCell:create( ... )
	-- body
	local view = FTNewLevelUpProsCell.new()
	CCBLoadFile('FTNewLevelUpProsCell', view)
	if view:initView() then
		return view
	end
end

function FTNewLevelUpProsCell:initView( ... )
	-- body
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
    self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
    self.bagModel = self.control:getBagModel()
	return true
end

function FTNewLevelUpProsCell:refreshCell(info , idx)
	--{effect = key, total = value, effectConfig = effectConfig, comb = value} effect作用号 total总的属性值 effectConfig作用号的配置 comb套装属性加成
    local nowEffect = info.effect
    local nextEffect = info.next
    local effectConfig = nowEffect.effectConfig
    local num = nowEffect.num
    local quality = self.configModel:getFTEffectQuality(nowEffect.effect, num)
    quality = 1 --固定属性的颜色值为白色
    self.m_name:setString(getLang('9711928')..getLang(effectConfig.dialog))
    FTIconBase:setNameColor(self.m_name, quality)
    
    local strValue = self.control:getValueByValueType(num, effectConfig.valuetype)
	self.m_value:setString(strValue)
    FTIconBase:setNameColor(self.m_value, quality)
    
    local nextStr = ''
    if not table.isNilOrEmpty(nextEffect) then
        strValue = self.control:getValueByValueType(nextEffect.num-nowEffect.num, effectConfig.valuetype)
        nextStr = table.concat({'+', strValue}, '')
    else
        nextStr = 'max'
    end
    self.m_nextValue:setString(nextStr)
    FTIconBase:setNameColor(self.m_nextValue, quality)
end

function FTNewLevelUpProsCell:onEnter(  )
	
end

function FTNewLevelUpProsCell:onExit(  )
	
end

return FTNewLevelUpProsCell