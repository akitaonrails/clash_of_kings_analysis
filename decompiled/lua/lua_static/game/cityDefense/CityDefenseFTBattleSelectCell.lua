--[[********************************************************************************************
 ***                                      COK - 守城阵法                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    守城阵法 阵法页cell                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local CityDefenseFTBattleSelectCell = class("CityDefenseFTBattleSelectCell",function ( )
    return CCTableViewCell:create()
end)

function CityDefenseFTBattleSelectCell:create()
    local cell = CityDefenseFTBattleSelectCell.new()
    Drequire("game.cityDefense.CityDefenseFTBattleSelectCell_ui"):create(cell)
    if cell:init() then
        return cell
    end
end

function CityDefenseFTBattleSelectCell:init()
	self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
	for i=1,4 do
        local node = self.ui.m_rootNode:getChildByTag(i)
        node:setVisible(false) 
    end
    return true
end

function CityDefenseFTBattleSelectCell:refreshCell(info, idx)
	self.m_info = info
	self.m_idx = idx
	for i,v in ipairs(info) do
		self:refreshItem(i,v)
	end
end

function CityDefenseFTBattleSelectCell:refreshItem( i,data )
	-- 刷新每一个cell
	local node = self.ui.m_rootNode:getChildByTag(i)
    node:setVisible(true)
    local select = data.select
    local params = data.params --父类传进来的参数
    local openType = params.openType
    self.m_excludeIds = params.excludeIds
    self.ui['m_selectSpr'..i]:setVisible(select)
    self.ui['m_onDefenseIcon'..i]:setVisible(false)
    local page = self.m_idx*4+i
    local pageInfo = self.bagModel:getPageByIdx(page)
    local state = tonumber(pageInfo.state)

    if openType ~= 3 then
        if state == -1 or tonumber(pageInfo.defence) == 1 then
            --守城
            self.ui['m_stateLabel'..i]:setString(getLang('9700224'))
            self.ui['m_onDefenseIcon'..i]:setVisible(true)
        elseif state == 1 or pageInfo.deadMarch then
            --出征
            self.ui['m_stateLabel'..i]:setString(getLang('9700225'))
        else
            --正常
            self.ui['m_stateLabel'..i]:setString('')
        end
    else
        --正常
        self.ui['m_stateLabel'..i]:setString('')
    end
    if self.m_excludeIds[tostring(page)] then
        self.ui['m_stateLabel'..i]:setString(getLang('173148')) --173148=使用中
    end
    local name = self.bagModel:getPageNameByIdx(page)
    self.ui['m_nameLabel'..i]:setString(name)
end

function CityDefenseFTBattleSelectCell:onSelectItem( page, data )
	-- body
    local params = data.params --父类传进来的参数
    local tpe = params.type -- 1/选择守护阵法界面 0/出征选择
    local openType = params.openType --0:出征选择界面  1:编队MarchFormationView 2死斗 3忽略出征/防守状态
	local pageInfo = self.bagModel:getPageByIdx(page)
    local state = tonumber(pageInfo.state)
    if self.m_excludeIds[tostring(page)] then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("173148")) --173148=使用中
        return
    end
    if openType ~= 1 and openType ~= 3 then
        if state == -1 or tonumber(pageInfo.defence) == 1 then
        	--守城
        	-- CCCommonUtilsForLua:call("flyHint","","",getLang("9700224"))--守城中
            gNotifierCenter:trigger(Events.FTBattleItemSelect, page)
        elseif state == 1 or pageInfo.deadMarch then
        	--出征
        	CCCommonUtilsForLua:call("flyHint", "", "", getLang("9700225"))--9700225=出征中
        else
        	--正常
        	gNotifierCenter:trigger(Events.FTBattleItemSelect, page)
        end
    else
        gNotifierCenter:trigger(Events.FTBattleItemSelect, page)
    end
end

function CityDefenseFTBattleSelectCell:onClickSpr1( ... )
	-- body
	local page = self.m_idx*4+1
	self:onSelectItem(page, self.m_info[1])
end
function CityDefenseFTBattleSelectCell:onClickSpr2( ... )
	-- body
	local page = self.m_idx*4+2
	self:onSelectItem(page, self.m_info[2])
end
function CityDefenseFTBattleSelectCell:onClickSpr3( ... )
	-- body
	local page = self.m_idx*4+3
	self:onSelectItem(page, self.m_info[3])
end
function CityDefenseFTBattleSelectCell:onClickSpr4( ... )
	-- body
	local page = self.m_idx*4+4
	self:onSelectItem(page, self.m_info[4])
end

return CityDefenseFTBattleSelectCell
