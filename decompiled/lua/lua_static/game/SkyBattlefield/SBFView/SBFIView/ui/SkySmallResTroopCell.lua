-- @Author: yanwei
-- @Date: 2022-08-10 10:57:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-10 10:57:09
-- 道具田 士兵cell
local ResourceItemDetailCell = class('ResourceItemDetailCell', cc.Node)

function ResourceItemDetailCell:create()
    local cell = ResourceItemDetailCell.new()
    CCBLoadFile('ResourceItemDetailCell', cell)
    cell:initView()
    return cell
end

function ResourceItemDetailCell:initView()
    
end

function ResourceItemDetailCell:refreshCell(info, idx)
    
end

return ResourceItemDetailCell