--[[ 
    皮肤羁绊-单元格
    2019.4.25   Awen
 ]]
local AvatarFetterCell = class("AvatarFetterCell", cc.TableViewCell)
local CELL_COUNT = 2

function AvatarFetterCell:create()
    local cell = AvatarFetterCell.new()
    Drequire("game.avatar.AvatarFetterCell_ui"):create(cell, 0)
    cell:initView()
    return cell
end

function AvatarFetterCell:initView()
    for i = 1, CELL_COUNT do
        local node = self.ui['m_nodeItem'..i]
        if node then
            node:setUseTouchScale(true)
        end
    end
end

function AvatarFetterCell:onEnter()
    self.ui.m_btnBg1:setSwallowsTouches(false)
    self.ui.m_btnBg2:setSwallowsTouches(false)
end

function AvatarFetterCell:onExit()
    self.ui.m_btnBg1:setSwallowsTouches(true)
    self.ui.m_btnBg2:setSwallowsTouches(true)
end

function AvatarFetterCell:refreshCell(data, idx)
    self.v_data = data
    for i=1,CELL_COUNT do
        if data[i] then
            self.ui['m_nodeItem'..i]:setVisible(true)
            -- 名称
            self.ui['m_labelTitle'..i]:setString(getLang(data[i].name))
            -- 进度
            self.ui['m_labelProcess'..i]:setString(data[i].process)
            -- 图标
            if data[i].icon then
                local _icon = CCLoadSprite:createSprite(data[i].icon..'.png')
                if _icon then
                    self.ui['m_nodeIcon'..i]:addChild(_icon)
                end
            end
        else
            self.ui['m_nodeItem'..i]:setVisible(false)
        end
    end
end

function AvatarFetterCell:onClickBtnBg1(pSender, event)
    XEvtTimer:post("AvatarFetterView:openAGroup", {
        id = self.v_data[1].id
    })
end

function AvatarFetterCell:onClickBtnBg2(pSender, event)
    XEvtTimer:post("AvatarFetterView:openAGroup", {
        id = self.v_data[2].id
    })
end

return AvatarFetterCell