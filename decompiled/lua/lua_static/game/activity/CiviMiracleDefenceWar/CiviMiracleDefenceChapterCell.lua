--@Description: 选择章节列表cell
--@Author: HanXiaoQiang
--@Date: 2019-12-18 12:05:39
--@LastEditTime: 2019-12-18 12:05:47
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceChapterCell = class("CiviMiracleDefenceChapterCell",function() return CCTableViewCell:new() end)

function CiviMiracleDefenceChapterCell:create()
    local cell = CiviMiracleDefenceChapterCell.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceChapterCell_ui"):create(cell)
    cell:init()
    return cell
end

function CiviMiracleDefenceChapterCell:init()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(false)
end

function CiviMiracleDefenceChapterCell:refreshCell(info,idx)    
    self.index = idx + 1
    self.parent = info.parent
    self.onSelect = info.select

    local scale = self.onSelect and 1 or 0.85
    self.ui.m_sprNode:setScale(scale)
    if self.ui.m_nodeSel then
        self.ui.m_nodeSel:setVisible(self.onSelect)
    end

    local lockCount = 0
    for index, value in ipairs(info.data) do
        if value.state == CiviMiracleConstData.MissionType.Unlock then
            lockCount = lockCount + 1
        end
    end
    local locked = lockCount == #info.data
    self.ui.m_lockSprite:setVisible(locked)

    local spriteName = "civi_defence_chapter_"..info.group..".png"
    if CCLoadSprite:call("getSF",spriteName) then
        self.ui.m_iconNode:removeAllChildren()
        local spr = CCLoadSprite:call("createSprite",spriteName)
        spr:setScale(0.9)
        CCCommonUtilsForLua:setSpriteGray(spr, locked)
        self.ui.m_iconNode:addChild(spr)
    end
    -- self:setScale(scale)
    self.ui.m_chapterName:setString(getLang(info.groupName))
end

function CiviMiracleDefenceChapterCell:onTouchBegan(x,y)
    self.onTouch = nil
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = ccp(x,y)
        return true
    end
end

function CiviMiracleDefenceChapterCell:onTouchMoved(x,y)
    if self.onTouch then
        if ccpDistance(self.onTouch,ccp(x,y)) > 20 then
            self.onTouch = nil
        end
    end
end

function CiviMiracleDefenceChapterCell:onTouchEnded( x,y )
    if self.onTouch and ccpDistance(self.onTouch,ccp(x,y)) < 20 then
        if self.parent and not self.onSelect then
            self.onSelect = false
            self.parent:onSelectChapter(self.index)
        end
    end
end

return CiviMiracleDefenceChapterCell