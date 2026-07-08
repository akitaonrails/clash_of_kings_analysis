
---十大王国 排行榜cell
local TenKingdomsRankCell = class("TenKingdomsRankCell", function()
    return CCTableViewCell:new() 
end)

function TenKingdomsRankCell:create()
    local view = TenKingdomsRankCell.new()
    Drequire("game.TenKingdoms.TenKingdomsRankCell_ui"):create(view, 0)
    return view
end
function TenKingdomsRankCell:refreshCell(info, idx)
    --头像
    self:createHead(info.u_info)
    --排名
    self.ui.m_rankLabel:setString(info.rank)
    --王国
    self.ui.m_sNumLabel:setString(getLang("110023",info.sid))
    if info.u_info.name then
        local name = info.u_info.abbr ~= "" and table.concat({"(",info.u_info.abbr,")",info.u_info.name}) or info.u_info.name
        self.ui.m_pNameLabel:setString(name) 
    end
    --贡献值
    self.ui.m_numLabel:setString(info.score)

end
function TenKingdomsRankCell:createHead(u_info)
     --头像
    local u_info = u_info
    self.ui.m_headNode:removeAllChildren()
    local pic = u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local head = CCLoadSprite:call("createSprite", pic)

    CCCommonUtilsForLua:call("setSpriteMaxSize", head, 60, true)
    self.ui.m_headNode:addChild(head)
    local picVer = tonumber(u_info.picVer or 0)
    local uid = u_info.uid
    local m_headImgNode = HFHeadImgNode:call("create")
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        m_headImgNode:call(
            "initHeadImgUrl2",
            self.ui.m_headNode,
            CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
            1.0,
            60,
            true
        )
    end
end
function TenKingdomsRankCell:onEnter()
end
function TenKingdomsRankCell:onExit()
end

return TenKingdomsRankCell