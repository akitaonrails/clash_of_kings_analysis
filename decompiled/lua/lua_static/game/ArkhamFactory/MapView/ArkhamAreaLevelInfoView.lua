--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                     区域 房间地图 等级信息                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamAreaLevelInfoView = class("ArkhamAreaLevelInfoView",
function()
    return PopupBaseView:create()
end
)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
 function ArkhamAreaLevelInfoView:create(areaId)
    local view = ArkhamAreaLevelInfoView.new()
    Drequire("game.ArkhamFactory.MapView.ArkhamAreaLevelInfoView_ui"):create(view, 0)
    if view:initView(areaId) then
        return view
    end
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamAreaLevelInfoView:initView(areaId)
    self.ui.m_title:setString(getLang("672458")) --672458=区域等级说明
    self.ui.m_des:setString(getLang("672459")) --672459=当前区域等级
    self.ui.m_areaLevelTitle:setString(getLang("672460")) --672460=区域等级
    self.ui.m_areaLevelDes:setString(getLang("9200629")) --9200629=属性加成
    self.ui.m_leveldes:setString(getLang("672476")) --672476=区域等级为当前区域内所有房间等级之和

    local areaLevel = ArkhamFactoryController:getAreaLevelById(areaId)
    local label = Drequire("game.components.SimpleBitmapLabel").new()
	label:setFontPrefix("Common666_")
	label:setSpace(-10)
	label:setString( tostring(areaLevel) )
	label:setAnchorPoint(ccp(0.5, 0.5) )
    label:setPositionX(#tostring(areaLevel)*-7)
	label:setCascadeOpacityEnabled(true)
	self.ui.m_numNode:addChild(label)

    local nextLevel = tonumber(areaLevel) + 5
    local levelConfig = ArkhamFactoryController:findAreaLevelConfigById(areaId)
    local listData = {}
    for _, v in pairs(levelConfig) do
        if tonumber(v.area_level) <= nextLevel then 
            table.insert(listData, v)
        end
    end

    table.sort(listData,function(a, b) return atoi(a.area_level) < atoi(b.area_level) end)
    self.ui:setTableViewDataSource("m_levelList", listData)

    return true
end

--[[********************************************************************************************
* onCloseClick -- 关闭视图                                                                     *
*                                                                                             *
*=============================================================================================]]
function ArkhamAreaLevelInfoView:onCloseClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

return ArkhamAreaLevelInfoView