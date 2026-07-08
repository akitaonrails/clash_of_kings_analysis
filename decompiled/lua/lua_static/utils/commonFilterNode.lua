-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 通用过滤节点

local commonFilterNode = class("commonFilterNode", cc.Node)
function commonFilterNode:ctor(params)
	utils.getExtendClass( "Template_ui" ):create(self,"commonFilterNode.ccbi",0,viewSize,true,
    {'onClickSelect'})
    self:initNode(params)
end

function commonFilterNode:initNode(params)
    self.m_data = params
    self.ui.m_descLabel:setString(params.selectDecs)
    self.ui.m_selectSpr:setVisible(params.status)
end

function commonFilterNode:setSelectStatus(status)
    self.m_data.status = status
    self.ui.m_selectSpr:setVisible(status)
end

function commonFilterNode:onClickSelect(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    self.m_data.status = not self.m_data.status
    self.ui.m_selectSpr:setVisible(self.m_data.status)
    if self.m_data.onSelected then
        self.m_data.onSelected(self.m_data.group_idx, self.m_data.idx, self.m_data.status)
    end
end

return commonFilterNode