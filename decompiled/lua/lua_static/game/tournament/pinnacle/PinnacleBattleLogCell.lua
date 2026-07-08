-- @Author: yanwei
-- @Date: 2021-03-02 17:34:26
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-02 17:34:26
-- 战斗记录cell
local PinnacleBattleLogCell = class('PinnacleBattleLogCell', cc.TableViewCell)

function PinnacleBattleLogCell:create(ctr)
    local cell = PinnacleBattleLogCell.new()
    CCBLoadFile('PinnacleBattleLogCell', cell)
    cell:initView(ctr)
    return cell
end

function PinnacleBattleLogCell:initView(ctr)
    self.control = ctr
end

function PinnacleBattleLogCell:refreshCell(info, mailUid, idx)
    self.m_info = info
    self.m_mailUid = mailUid
    local stringTbl = self.control:getStringTbl()

	self.m_text1:setString(self.control:getNameExO(info))
	self.m_text2:setString(getLang('52045041', idx+1)) -- 52045041=队列{0}战报
	self.m_headBg:removeAllChildren()
	self.control:makeHeadO(info,self.m_headBg)
	CCCommonUtilsForLua:setButtonTitle(self.m_checkBtn, getLang(stringTbl.ChaKanZhanBao))
	
	-- results 子战斗结果 0胜利 1失败
	local result = info.type
	local results = info.results
	if results then
		result = results[idx+1] or result
	end
	local tip = (result == "0" or result == "2") and stringTbl.ShengLiLog or stringTbl.ShiBaiLog
	--新增字段容错
	info.deltaCoin = info.deltaCoin or ""
	if atoi(info.deltaCoin) > 0 then
		-- if tip == stringTbl.ShengLi then tip = stringTbl.ShengLiNew end
		-- if tip == stringTbl.ShiBai then tip = stringTbl.ShiBaiNew end
	end
	local deltaCup = atoi(info.deltaCup)
    self.m_text3:setString(getLang(tip, math.abs(deltaCup)))
end

function PinnacleBattleLogCell:onCheckClick(pSender, event)
	if self.m_mailUid then
		if self.m_mailUid == "emptymail" then
			--* 0 攻击胜利 * 1 攻击失败 * 2 防守胜利 * 3 防守失败
			if self.m_info.type == "0" or self.m_info.type == "1" then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("173357"))
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("173358"))
			end
			return
		end

		if true then 
			local params = {
				mailId = self.m_mailUid,
				createTime = atoi(self.m_info.cTime) * 1000
			}

			self.control:requestMailNew(params)
		else
			--本地有缓存读本地缓存邮件 因为后台只存500封 通过后台很有可能看不了 同时减轻后台压力
			local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
			if mailInfo then
				MailController:call("showMailPopupFromAnroid", mailInfo)
			else
				self.control:requestMail(self.m_mailUid)
			end
		end
	end
end

return PinnacleBattleLogCell