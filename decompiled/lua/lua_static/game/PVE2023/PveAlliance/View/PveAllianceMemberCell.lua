---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟成员Cell
---------------------------------------------------------------------------------------------
local PveAllianceMemberCell = class("PveAllianceMemberCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveAllianceMemberCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveAllianceMemberCell.ccbi",0,viewSize,true,{
    })
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveAllianceMemberCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self:setPlayerHeadIcon(info.u_info)
    self.ui.m_name:setString(info.name)
    self.ui.m_power:setString(info.power)
    self.ui.m_levelTxt:setString('Lv.' .. info.level)

    if info.online == '1' then
        self.ui.m_onlineSpr:setVisible(true)
        self.ui.m_onlineLabel:setString(getLang('52145751'))
        self.ui.m_offlineLabel:setString('')
    else
        self.ui.m_onlineSpr:setVisible(false)
        self.ui.m_onlineLabel:setString('')
        local offline_time = (utils.getTime() - atoi(info.lastOnlineTime)) / 1000

        if offline_time < SEC_OF_MIN  then
            self.ui.m_offlineLabel:setString(getLang("112136")) -- 刚刚
        elseif offline_time < SEC_OF_HOUR then --分钟
           local minite =  math.floor(offline_time / SEC_OF_MIN)
            self.ui.m_offlineLabel:setString(minite..getLang('112137')) --几分钟前
        elseif offline_time < SEC_OF_DAY then
            local hour = math.floor(offline_time / SEC_OF_HOUR)
            self.ui.m_offlineLabel:setString(getLang('3200099', hour))  --3200099={0}小时前
        else
            local day = math.floor(offline_time / SEC_OF_DAY)
            self.ui.m_offlineLabel:setString(getLang('3200097', day))  --3200097={0}天前
        end
    end
end
---------------------------------------------------------------------------------------------
-- setPlayerHeadIcon -- 设置玩家头像
---------------------------------------------------------------------------------------------
function PveAllianceMemberCell:setPlayerHeadIcon(u_info)
    local pic = u_info and u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    self.ui.m_headNode:removeAllChildren()
    local head = CCLoadSprite:call("createSprite", pic)
    head:setScale(0.5)
    self.ui.m_headNode:addChild(head)
    local picVer = tonumber(u_info and u_info.picVer or 0)
    local uid = self.m_info.uid
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, "", picVer, 75)
    self.ui.m_kuangNode:removeAllChildren()
    self.ui.m_kuangNode:addChild(headIcon)
end
return PveAllianceMemberCell

