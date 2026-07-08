-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-24 16:55:35

--[[
    描述:建筑上图标轮播
]]

local bubbleIcon = class("bubbleIcon",cc.Node)
utils.bubbleIcon = bubbleIcon

function bubbleIcon:ctor( params,turn_dt )
    self.m_params = params or {}
    self.m_turn_dt = turn_dt or 5
    self.m_allIcons = {}
    self.m_turnTag = 121
    self.m_show_ing = false
    self.m_now_idx = 0
end

function bubbleIcon:setCreateFunc( func,idx )
    if not idx then
        return
    end
    if table.isNilOrEmpty(self.m_params and self.m_params[idx]) then
        return
    end
    self.m_params[idx].create_icon_func = func
end

function bubbleIcon:isAnyConditionOK(  )
    for _,v in ipairs(self.m_params) do
        if v.check_open_func and v.check_open_func() then
            return true
        end
    end
    return false
end

function bubbleIcon:tryCreateIcons(  )
    local additional_node
    for _,v in ipairs(self.m_params) do
        if v.check_open_func and v.check_open_func() then
            local tn
            local s = v.create_icon_func and {v.create_icon_func()} or {}
            tn,additional_node = unpack(s)
            if tn then
                table.insert(self.m_allIcons,tn)
            end
        end
    end
    return additional_node
end

function bubbleIcon:showIconByIndex( idx )
    for i,v in ipairs(self.m_allIcons) do
        v:setVisible(i == idx)
    end
end

function bubbleIcon:setShow( isShow )
    if isShow then
        local icon_num = #self.m_allIcons
        if icon_num <= 0 then
            return
        elseif icon_num == 1 then
            self.m_allIcons[1]:setVisible(isShow)
        else
            if self.m_show_ing then
                return
            end
            self.m_show_ing = true
            local act = utils.getDelayAction(self.m_turn_dt,function (  )
                self.m_show_ing = false
            end)
            act:setTag(self.m_turnTag)
            self:runAction(act)

            self.m_now_idx = (self.m_now_idx or 0) % icon_num + 1
            self:showIconByIndex(self.m_now_idx)
        end
    else
        self:stopActionByTag(self.m_turnTag)
        self.m_show_ing = false
        self.m_now_idx = 0
        for _,v in ipairs(self.m_allIcons) do
            v:setVisible(false)
        end
    end
end

return bubbleIcon