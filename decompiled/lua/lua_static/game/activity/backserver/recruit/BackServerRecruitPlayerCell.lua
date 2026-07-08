--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归招募 招募的玩家列表                                      *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerRecruitPlayerCell = class("BackServerRecruitPlayerCell",
function()
    return cc.Layer:create()
end
)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerRecruitPlayerCell:create(idx)
	local cell = BackServerRecruitPlayerCell.new()
    cell.ctl = require("game.activity.backserver.recruit.BackServerRecruitController").getInstance()
	Drequire("game.activity.backserver.recruit.BackServerRecruitPlayerCell_ui"):create(cell)
	return cell
end

 --[[********************************************************************************************
 * refreshCell -- 刷新数据                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitPlayerCell:refreshCell(info, idx)
	self.data = info
	local star = 0
	self.ui.m_nameLabel:setString( getLang("365001") ) --365001=虚位以待
	
	self.ui.m_avatarNode:removeAllChildren()
	if info.userInfo then 
		self.ui.m_nameLabel:setString( info.userInfo.name .. "#" .. info.userInfo.sid)
		self.ui.m_nameLabel:setPositionY(83)
		star = tonumber(info.userInfo.star)
		self.ui.m_unbindBtn:setVisible(true)

		--玩家头像
		local headBg = CCLoadSprite:call("createSprite", "Activities_icon_frame1.png")
		self.ui.m_avatarNode:addChild( headBg )

		local info_pic      = info.userInfo.pic
        local info_picVer   = tonumber(info.userInfo.picVer) or 0
        local info_uid      = info.userInfo.uid
        local info_picfraId = ""

        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 68)
		self.ui.m_avatarNode:addChild( headIcon )
	else
		self.ui.m_unbindBtn:setVisible(false)
		self.ui.m_nameLabel:setPositionY(60)
		--玩家头像
		local bg = CCLoadSprite:call("createScale9Sprite", "UI_world_Frame.png")
		bg:setContentSize(cc.size(68, 68))
		self.ui.m_avatarNode:addChild( bg )
	end
	
	for index = 1, 4 do
		if index <= star then
			self.ui["m_star"..index]:setVisible(true)
		else
			self.ui["m_star"..index]:setVisible(false)
		end
	end
end

function BackServerRecruitPlayerCell:onRewardOpenClick()
    self.ctl:openPlayerReward(self.data)
end

function BackServerRecruitPlayerCell:onDeleteClick()
    self.ctl:deletePlayer(self.data.slotId)
end

return BackServerRecruitPlayerCell