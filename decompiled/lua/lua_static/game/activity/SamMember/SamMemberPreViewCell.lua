-- @Author:fenghaibin 
-- @Date: 2021-09-29
-- @Description: 山姆会员活动 预览页面 cell

local SamMemberPreViewCell = class("SamMemberPreViewCell", cc.TableViewCell)
function SamMemberPreViewCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SamMemberPreViewCell.ccbi",0,nil,true)
end

function SamMemberPreViewCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SamMember.SamMemberMgr").getInstance()
    end
    return self.m_mgrIns
end

function SamMemberPreViewCell:refreshCell( info, idx )
    if info and info.title then
        self.ui.m_nodeTitle:setVisible(true)
        self.ui.m_nodeItem:setVisible(false)

        -- 图标
        self.ui.m_nodeTitleIcon:removeAllChildren()
        local _iconName = info.icon..".png"
        local _iconFrame = CCLoadSprite:call("getSF", _iconName)
        if _iconFrame then
            local _iconSpr = CCLoadSprite:createSprite(_iconName)
            if _iconSpr then
                CCCommonUtilsForLua:call("setSpriteMaxSize", _iconSpr, 65, false)
                self.ui.m_nodeTitleIcon:addChild(_iconSpr)
            end
        end

        -- 标题
        self.ui.m_labelTitle:setString(getLang(info.title))
    else
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeItem:setVisible(true)

        -- 图标
        local rwd_data = self:getMgrIns():getRewards(info.reward)
        self.ui.m_nodeItemIcon:removeAllChildren()
        LibaoCommonFunc.createRewardItemInfo(rwd_data.data[1], self.ui.m_nodeItemIcon, 60, 
        self.ui.m_labelName, self.ui.m_numLabel, nil, true)

        -- 概率
        if info.rate then
            self.ui.m_labelCount:setString(string.format("%.4f%%", info.rate))
        else
            self.ui.m_labelCount:setString("")
        end
    end
end

return SamMemberPreViewCell