

local KingdomMilepostTaskRankCell = class("KingdomMilepostTaskRankCell", function ()
	return cc.Layer:create()
end)

function KingdomMilepostTaskRankCell:create()
	local view = KingdomMilepostTaskRankCell.new()
	Drequire("game.KingdomMilepost.details.KingdomMilepostTaskRankCell_ui"):create(view, 0)
	return view
end

function KingdomMilepostTaskRankCell:refreshCell(info, idx)
    if info.rankTypeFromKing == "33" then 
        local rankNum = tonumber(info.rank)
        if rankNum <=3 then 
            self.ui.m_indexIcon:setVisible(true)
            self.ui.m_indexLabel:setVisible(false)
            local iconName = "Alliance_Ranking"..tostring(rankNum+1)..".png"
            self.ui.m_indexIcon:setSpriteFrame(CCLoadSprite:call("loadResource", iconName))
        else
            self.ui.m_indexIcon:setVisible(false)
            self.ui.m_indexLabel:setVisible(true)
            self.ui.m_indexLabel:setString( tostring(rankNum) )
        end

        local pic = info.u_info and info.u_info.pic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        self.ui.m_headNode:removeAllChildren()

        local picVer = tonumber(info.u_info and info.u_info.picVer or 0)
        local uid = info.uid
        local picfraId = info.u_info and info.u_info.picfraId
        picfraId = picfraId or ""
        
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 68)
        self.ui.m_headNode:addChild(headIcon)

        
        local head = CCLoadSprite:call("createSprite", pic)
        head:setScale(0.5)
        self.ui.m_headNode:addChild(head)
        self.ui.m_headNode:setScale(0.7)

        local str = info.u_info.name
        if info.u_info.abbr and info.u_info.abbr ~= "" then
            -- str = "(" .. info.u_info.abbr .. ") " .. str
            str = string.join("", "(" , info.u_info.abbr , ") " , str)
        end
        self.ui.m_nameLable:setString(str)
    end
    -----------------------
    if info.rankTypeFromKing == "34" then 
        self.ui.m_nameLable:setString(info.alliancename)
        if idx <3 then 
            self.ui.m_indexIcon:setVisible(true)
            self.ui.m_indexLabel:setVisible(false)
            local iconName = "Alliance_Ranking"..tostring(idx+2)..".png"
            self.ui.m_indexIcon:setSpriteFrame(CCLoadSprite:call("loadResource", iconName))
        else
            self.ui.m_indexIcon:setVisible(false)
            self.ui.m_indexLabel:setVisible(true)
            self.ui.m_indexLabel:setString( tostring(idx+1) )
        end

        self.ui.m_headNode:removeAllChildren()
        self.ui.m_headNode:setAnchorPoint(cc.p(0.5, 0.5))
        self.ui.m_headNode:setContentSize(cc.size(100,100))

        local scaleP = 0.2
        local scaleN = 0.5
        local info_icon = info.icon
        if info_icon==nil or info_icon=="" then
            pic = CCLoadSprite:call("createSprite", "Allance_flay.png")
            pic:setScale(scaleP)
            self.ui.m_headNode:addChild(pic)
            pic:setPosition(100 * scaleN, 100 * scaleN)
        else
            local mpic = info_icon .. ".png"
            local flag = AllianceFlagPar:call("create", mpic)
            local flagLayer = tolua.cast(flag, "cc.Layer")
            flagLayer:setScale(scaleP)
            self.ui.m_headNode:addChild(flagLayer)
            flagLayer:setPosition(100 * scaleN, 100 * scaleN)
        end
    end
end

return KingdomMilepostTaskRankCell