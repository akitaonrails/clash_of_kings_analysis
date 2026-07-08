--年夜饭排行

local NewYearDinnerRankCell = class("NewYearDinnerRankCell", CCTableViewCell)

function NewYearDinnerRankCell:create()
    local view = NewYearDinnerRankCell.new()
    CCBLoadFile("NewYearDinnerRankCell", view)
    view:initView()
    return view
end

function NewYearDinnerRankCell:initView()
    
end

function NewYearDinnerRankCell:refreshCell(info, idx)

    self.m_rankLabel:setString(info.rank)
    self.m_pNameLabel:setString(info.nickName)
    self.m_scoreLabel:setString(info.score)
    local level = tonumber(info.level) or 0
    local lvImg = string.format('Alliance_R%d.png', level)
    local scale = 1
    if level == 5 then
        lvImg = 'icon_Alliance_05.png'
        scale = 0.5
    elseif level == 0 then
        lvImg = 'newAlliance_icon.png'
        scale = 0.6
    end
    self.m_levelSpr:setScale(scale)
    self.m_levelSpr:setSpriteFrame(CCLoadSprite:call("loadResource", lvImg))
    --head
    self.m_headNode:removeAllChildren()
    self.m_kuangNode:removeAllChildren()
    self.m_sprBg2:setVisible(false)
    self.m_rankLabel:setColor(cc.c3b(251,235,187))
    self.m_pNameLabel:setColor(cc.c3b(251,235,187))
    self.m_scoreLabel:setColor(cc.c3b(251,235,187))
    local u_info = info.u_info
    if u_info then
        local pic = u_info.pic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        local picVer = tonumber(u_info.picVer or 0)
        local uid = info.uid
        local picfraId = u_info.picfraId or ""
        
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 68)
        self.m_kuangNode:addChild(headIcon)
        
        if uid == utils.getSelfUid() then
            self.m_sprBg1:setVisible(false)
            self.m_sprBg2:setVisible(true)
            self.m_rankLabel:setColor(cc.c3b(255,227,131))
            self.m_pNameLabel:setColor(cc.c3b(255,227,131))
            self.m_scoreLabel:setColor(cc.c3b(255,227,131))
        else
            self.m_sprBg1:setVisible(true)
            self.m_sprBg2:setVisible(false)
            self.m_rankLabel:setColor(cc.c3b(251,235,187))
            self.m_pNameLabel:setColor(cc.c3b(251,235,187))
            self.m_scoreLabel:setColor(cc.c3b(251,235,187))
        end
    else if info.icon then
        local pic = info.icon
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        self.m_headNode:removeAllChildren()
        local head = CCLoadSprite:call("createSprite", pic,  CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        head:setScale(0.40)
        self.m_headNode:addChild(head)

        if info.nickName == GlobalDataCtr.getPlayerName() then
            self.m_sprBg1:setVisible(false)
            self.m_sprBg2:setVisible(true)
            self.m_rankLabel:setColor(cc.c3b(255,227,131))
            self.m_pNameLabel:setColor(cc.c3b(255,227,131))
            self.m_scoreLabel:setColor(cc.c3b(255,227,131))
        else
            self.m_sprBg1:setVisible(true)
            self.m_sprBg2:setVisible(false)
            self.m_rankLabel:setColor(cc.c3b(251,235,187))
            self.m_pNameLabel:setColor(cc.c3b(251,235,187))
            self.m_scoreLabel:setColor(cc.c3b(251,235,187))
        end
    end
    end
end

return NewYearDinnerRankCell