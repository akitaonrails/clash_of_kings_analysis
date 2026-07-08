-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-25 17:22:41

--[[
    描述:适配pad popupview 界面
]]

local adaptPadPopView = class("adaptPadPopView")
utils.adaptPadPopView = adaptPadPopView

function adaptPadPopView:ctor( tNode,ui_self,topMargin,centerFlag )
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:adaptPopUpView(tNode,ui_self,topMargin,centerFlag)
	end
end

function adaptPadPopView:adaptPopUpView( tNode,ui_self,topMargin,centerFlag )
    if ui_self.m_had_adapt_popview___ then
        return
    end
    topMargin = topMargin or 0
    -- 加个保护 避免死循环
    local max_depth = 100
    local depth_cter = 0
    local find_to_ui_self = false
    local pa = nil
    local parents = {tNode}
    while true do
        depth_cter = depth_cter + 1
        if depth_cter >= max_depth then
            break
        end

        pa = (pa or tNode):getParent(  )
        if not pa then
            break
        end

        if pa == ui_self then
            find_to_ui_self = true
            break
        end

        -- 最后一个parent 不用加入缩放计算, 已经假定最后parent 的缩放为 缩放基础
        table.insert(parents,pa)
    end

    if find_to_ui_self then
        -- 确保用来确定尺寸的结点在界面上中心显示
        local node_size = tNode:getContentSize()
        -- 算出到根结点的累乘缩放
        local ts = 1
        for _,v in ipairs(parents) do
            ts = ts * v:getScaleY(  )
        end

        local node_show_size = cc.size(node_size.width * ts,node_size.height * ts)

        local ui_size = ui_self:getContentSize(  )
        -- 显示的尺寸没有超框 不处理
        if node_show_size.height + 2 * topMargin < ui_size.height then
            return
        end

        local show_size_height_margin = node_show_size.height + 2 * topMargin
        local ts = ui_size.height / show_size_height_margin
        local ori_scale = ui_self:getScale(  )
        local after_scale = ori_scale * ts
        ui_self:setScale( after_scale )
        ui_self.m_had_adapt_popview___ = true
    end
end

return adaptPadPopView