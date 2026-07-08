-- @Author: yanwei
-- @Date: 2020-12-01 19:55:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-12-01 19:57:02
local FTIconBase = Drequire('game.formationTrain.new.FTIconBase')
local FTNewLuckDrawPoolCell = class('FTNewLuckDrawPoolCell', CCTableViewCell, FTIconBase)

function FTNewLuckDrawPoolCell:create(  )
	-- body
	local view = FTNewLuckDrawPoolCell.new()
	CCBLoadFile('FTNewLuckDrawPoolCell', view)
	if view:initView() then
		return view
	end
end

function FTNewLuckDrawPoolCell:initView(  )
    -- body
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
    self.configModel = self.control:getConfigModel()
    self.m_max:setString(getLang('104776')..':')--最大
	return true
end

function FTNewLuckDrawPoolCell:refreshCell(info , idx, selects)
    self.info = info
    local quality = selects.quality
    local valuetype = info.valuetype
    local dialog = info.dialog
    local value = info.value
    self.m_name:setString(getLang(dialog))
    local strValue = self.control:getValueByValueType(value, valuetype)
    self.value:setString(strValue)
    self:setNameColor(self.value, quality)
end

return FTNewLuckDrawPoolCell