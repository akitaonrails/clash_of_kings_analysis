-- @Author:fenghaibin 
-- @Date: 2020-04-02
-- @Description: 新订阅功能 装扮cell

local NewSubscribeDressCell = class("NewSubscribeDressCell", cc.TableViewCell)
function NewSubscribeDressCell:create()
    local cell = NewSubscribeDressCell.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(cell,"Lua_subscribeDressPkgCell.ccbi",0,viewSize,true)
    if cell:initView() then
    	return cell
    end
end

function NewSubscribeDressCell:initView()
    return true
end

function NewSubscribeDressCell:refreshCell( info, idx)
    self.info = info
    if table.isNilOrEmpty(self.info) then
        return
    end
    self:setData(self.info)
end

function NewSubscribeDressCell:setData(data)
	if not data then 
		return 
	end
	if not self.isTblNodesInit then 
		self.isTblNodesInit = true
        self.tblNodes = {
            {picNode=self.ui.m_picNode1,itemNode=self.ui.m_itemsNode1}
            ,{picNode=self.ui.m_picNode2,itemNode=self.ui.m_itemsNode2}
            ,{picNode=self.ui.m_picNode3,itemNode=self.ui.m_itemsNode3}
            ,{picNode=self.ui.m_picNode4,itemNode=self.ui.m_itemsNode4}
        }
	end

	local desScaleNum = nil
	for k=1,4 do 
		local picNode = self.tblNodes[k].picNode
		local itemNode = self.tblNodes[k].itemNode
		itemNode:setVisible(data[k]~=nil)
		if data[k] then
			picNode:removeAllChildren() 
			local itemData = { type = 0, itemId = data[k].itemId, desScale=desScaleNum}
    		-- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
    		LibaoCommonFunc.createItemInfoShow(itemData, picNode, 100, nil, nil, nil, true)
    	end
    end
end

return NewSubscribeDressCell