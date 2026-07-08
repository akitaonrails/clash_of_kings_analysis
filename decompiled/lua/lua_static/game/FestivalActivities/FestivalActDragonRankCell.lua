
---昔日巨龙王者排行榜cell
local FestivalActDragonRankCell = class("FestivalActDragonRankCell", function()
    return CCTableViewCell:new() 
end)

function FestivalActDragonRankCell:create()
    local view = FestivalActDragonRankCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FestivalActDragonRankCell.ccbi",0,cellSize,true)
    return view
end
function FestivalActDragonRankCell:refreshCell(info, idx)
    --头像
    self:createHead(info.uinfo)
    --排名
    for i = 1, 3 do
        self.ui["m_numspr"..i]:setVisible(info.rank == i)
        self.ui["m_sprBG"..i]:setVisible(info.rank == i)
    end
    self.ui.m_sprBG4:setVisible(false )
    self.ui.m_numText:setVisible(info.rank > 3)
    self.ui.m_numText:setString(info.rank)
    --王国
    self.ui.m_lbServer:setString(info.sid)
    if info.uinfo.name then
        local name = info.uinfo.abbr ~= "" and table.concat({"(",info.uinfo.abbr,")",info.uinfo.name}) or info.uinfo.name
        self.ui.m_text1:setString(name) 
    end
    --找到人数 or 被找到人数
    self.ui.m_text3:setString(info.score)
    --请求下一页排行榜数据
    if info.requestNextPage then
        info.requestNextPage(idx + 1) 
    end

    
end
function FestivalActDragonRankCell:createHead(uinfo)
     --头像
    local u_info = uinfo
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
function FestivalActDragonRankCell:onEnter()
end
function FestivalActDragonRankCell:onExit()
end

return FestivalActDragonRankCell