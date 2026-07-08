-- @Author:fenghaibin 
-- @Date: 2022-08-02
-- @Description: 使用道具cell
local UseItemCell = class("UseItemCell", cc.TableViewCell)

function UseItemCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"UseMultySpeedCell.ccbi",0,nil,true)
end

function UseItemCell:refreshCell(info , idx) 
    local icon = CCCommonUtilsForLua:call("getIcon", info.itemId)
    self.ui.img_spr:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
    
    local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", info.itemId, "color"))
    local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", color)
    self.ui.bgIcon:setSpriteFrame(CCLoadSprite:call("loadResource", bgPicName))

    local description = CCCommonUtilsForLua:call("getPropById", info.itemId, "description")-- para="1;1;28800"
    self.ui.m_iconLabel:setString(getLang(description))

    local num = info.itemNum
    self.ui.m_numLabel:setString("x" .. num)

    --显示当前数量
    local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(info.itemId))
    if tinfo and tinfo:call("getCNT") > 0 then
        local cnt = tinfo:call("getCNT")
        self.ui.txt_goodsNum:setString(cnt)
    end
end

return UseItemCell