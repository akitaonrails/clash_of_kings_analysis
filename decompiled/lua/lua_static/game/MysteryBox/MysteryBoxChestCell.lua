-- @Author:fenghaibin 
-- @Date: 2020-07-15
-- @Description: 神秘宝箱获取物品展示页面CELL
local MysteryBoxChestCell = class("MysteryBoxChestCell", cc.TableViewCell)

function MysteryBoxChestCell:create()
    local cell = MysteryBoxChestCell.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(cell,"MysteryBoxChestCell.ccbi",0,viewSize,true,nil)
    return cell
end

function MysteryBoxChestCell:refreshCell( info, idx )
    if table.isNilOrEmpty(info) then
        return
    end
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_nodeChest, 35, self.ui.m_labDes, self.ui.m_labCount, nil, true)
end

return MysteryBoxChestCell