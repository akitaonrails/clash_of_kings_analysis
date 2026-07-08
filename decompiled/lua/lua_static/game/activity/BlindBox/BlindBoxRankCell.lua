
---十大王国 排行榜cell
local BlindBoxRankCell = class("BlindBoxRankCell", function()
    return CCTableViewCell:new() 
end)

function BlindBoxRankCell:create()
    local view = BlindBoxRankCell.new()
    Drequire("game.activity.BlindBox.BlindBoxRankCell_ui"):create(view, 0)
    return view
end

function BlindBoxRankCell:setTextPos(isSpecial)
    local first = 270
    local num = isSpecial == true and 3 or 2
    local tap = (640 - first)/num
    self.ui.m_lbCountry:setPositionX(first + tap/2)
    self.ui.m_lbTime:setPositionX(first + tap/2 + tap*1)
    self.ui.m_nodeAtlas:setPositionX(first + tap/2 + tap*2)
     --刷新标题位置
     self.ui.m_nodeAtlas:setVisible(isSpecial == true)
     self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
end
function BlindBoxRankCell:refreshCell(info,idx,isSpecial, theme)
    self.m_theme = theme
    self:setTextPos(isSpecial)
    --排名
    self.ui.m_lbRank:setString(info.rank)
    --头像
    self:createHead(info.u_info)
   
    --名字
    if info.u_info.name then
        local name = info.u_info.abbr ~= "" and table.concat({"(",info.u_info.abbr,")",info.u_info.name}) or info.u_info.name
        self.ui.m_lbName:setString(name) 
    end

    --王国
    self.ui.m_lbCountry:setString(getLang("110023",info.sid))
    --集齐时间
    local time = os.date("%Y-%m-%d %H:%M",tonumber(info.updateTime)/1000)
    self.ui.m_lbTime:setString(time)
    --请求下一页排行榜数据
    if info.requestNextPage then
        info.requestNextPage(idx + 1) 
    end
end

function BlindBoxRankCell:createHead(u_info)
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
    self.uid = uid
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
function BlindBoxRankCell:onEnter()
end
function BlindBoxRankCell:onExit()
end
function BlindBoxRankCell:onClickAtlas()
    if self.m_theme then
        self.ctrl:showAtlasViewTheme(self.m_theme)
    else
        self.ctrl:showAtlasView()
    end
end

return BlindBoxRankCell