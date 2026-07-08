
--battlepassbox 幸运之星cell
local BattlePassBoxCell = class("BattlePassBoxCell", function()
    return CCTableViewCell:new() 
end)

function BattlePassBoxCell:create()
    local view = BattlePassBoxCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BattlePassBoxCell.ccbi",0,cellSize,true)
    return view
end
function BattlePassBoxCell:refreshCell(info, idx)
    --创建文字
    self.info = info
    self.ui.m_lbNode:removeAllChildren()
    ---文字
    --self.showText = string.format("<s 20><c dbcc9bff>恭喜<c ffffffff><h%s@1><c dbcc9bff>获得<c ffffffff><h%s@1>", info.name, info.item)
    self:getshowText(info)

    self.size =  self.ui.m_lbNode:getContentSize()

    local escMap = {}
    escMap.name = info.name
    escMap.item = info.item
    local label = IFHyperlinkText:call("create1", self.showText,cc.size(self.ui.m_lbNode:getContentSize().width, 0), escMap, false, false)
    self.ui.m_lbNode:addChild( label)
    label:setAnchorPoint(ccp(0,0.5))
    label:setPosition(ccp(0,self.size.height/2))
   
    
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

function BattlePassBoxCell:getshowText(info)
    self.showText = getLang("671620", "<$ name>", "<$ item>") 
end


return BattlePassBoxCell