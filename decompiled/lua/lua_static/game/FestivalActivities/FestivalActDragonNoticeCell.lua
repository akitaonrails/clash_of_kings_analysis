
-----昔日巨龙王者界面消息墙cell
local FestivalActDragonNoticeCell = class("FestivalActDragonNoticeCell", function()
    return CCTableViewCell:new() 
end)

function FestivalActDragonNoticeCell:create()
    local view = FestivalActDragonNoticeCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FestivalActDragonNoticeCell.ccbi",0,cellSize,true)
    return view
end

function FestivalActDragonNoticeCell:refreshCell(info, idx)
    --创建文字
    self:createShowText(info)
    --时间
    local time = info.time/1000 or 0
   
    local now = getTimeStamp()
    if now > time then
        local left = now - time
        if left < 60  then
            self.ui.m_lbTime:setString(getLang("112136")) -- 刚刚
        elseif left < 3600 then --分钟
           local minite =  math.floor(left / 60)
            self.ui.m_lbTime:setString(minite..getLang('112137')) --几分钟前
        elseif left < 86400 then
            local hour = math.floor(left / 3600)
            self.ui.m_lbTime:setString(getLang('3200099', hour))  --3200099={0}小时前
        else
            local day = math.floor(left / 86400)
            self.ui.m_lbTime:setString(getLang('3200097', day))  --3200097={0}天前
        end
    end
end

function FestivalActDragonNoticeCell:createShowText(info)
   local textConfig1 = "<s 18><c ffffffff><$ name><c dbcc9bff>"
    local textConfig2 = "<c ffffffff><$ item><c dbcc9bff>"
    local showText = getLang("52044934",textConfig1,textConfig2) 
    local escMap = {}
    escMap.name = info.name
    escMap.item = info.num

    self.ui.m_lbNode:removeAllChildren()
    local size = self.ui.m_lbNode:getContentSize()
    local label = IFHyperlinkText:call("create1", showText,cc.size(size.width, 0), escMap, false, false)
    self.ui.m_lbNode:addChild( label)
    label:setAnchorPoint(ccp(0,0.5))
    label:setPosition(ccp(0,size.height/2))
end
return FestivalActDragonNoticeCell