-- 联盟排行榜ui

--派生
 


local AllianceBossRankView_DownCell = class("AllianceBossRankView_DownCell", function (  )
	return cc.TableViewCell:create()
	end)



require("game.allianceBoss.AllianceBossController")
 
 --type = 0 默认cell 1，2，3，4是难度标题
function AllianceBossRankView_DownCell:ctor( type, rankData,father) 
	
	
	self.father = father
	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "AllianceBossTopCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)

	-- 101465=未开启
	--self.m_noLabel:setString(getLang("101465"))
	self:addChild(node)

	self:setData(type,rankData )
	
end

function AllianceBossRankView_DownCell:setData( type,rankData )
		-- body
		self.rankData = rankData
		self.type = type

		if self.type == "title" then
			self.m_nodeRankRoot:setVisible(false)
			self.m_cellBgSprite:setVisible(false)
			self.m_Node2:setVisible(true)
			self.m_lvLabel:setString( AllianceBossController.getInstance():bossLev2String(rankData) )

			self.m_nameLabel:setString(getLang("165222"))
			self.m_timeLabel:setString(getLang("115235"))
		end

		if self.type == "data" then
			self.m_nodeRankRoot:setVisible(true)
			self.m_cellBgSprite:setVisible(true)
			self.m_Node2:setVisible(false)

			self.m_numLabel:setString( tostring( rankData.rank ) )
			self.m_numLabel:setVisible( tonumber( rankData.rank )>3 )
			self.m_numSprite1:setVisible(rankData.rank == "1")
			self.m_numSprite2:setVisible(rankData.rank == "2")
			self.m_numSprite3:setVisible(rankData.rank == "3")

			self.m_headNode:removeAllChildren()

			if #rankData.icon == 0 then
				rankData.icon = "Allance_flay"
			end
			 
			local spr = CCLoadSprite:call("createSprite", rankData.icon..".png")
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
			self.m_headNode:addChild(spr)
			

			self.m_allianceLabel:setString(  "("..rankData.abbr..")"..rankData.allianceName )
			self.m_bossNameLabel:setString(  rankData.leaderName )

			 
			self.m_timeLabelRank:setString(CC_SECTOA( tonumber(rankData.useTime )/1000.0) )
			
		end

-- 		abbr"         = "dou"
-- [15:05:40.630][104521c0][CRI](LUA) $$$ -             "allianceId"   = "ed9a76ed82494d83a0063683f7cbb719"
-- [15:05:40.630][104521c0][CRI](LUA) $$$ -             "allianceName" = "doudouchu"
-- [15:05:40.631][104521c0][CRI](LUA) $$$ -             "bossId"       = "9053509"
-- [15:05:40.631][104521c0][CRI](LUA) $$$ -             "icon"         = "Warhammer"
-- [15:05:40.631][104521c0][CRI](LUA) $$$ -             "leaderName"   = "豆豆4"
-- [15:05:40.631][104521c0][CRI](LUA) $$$ -             "rank"         = "1"
-- [15:05:40.631][104521c0][CRI](LUA) $$$ -             "uid"          = "5c9a7d4a7645494183bad1e0fa3632c2"
-- [15:05:40.631][104521c0][CRI](LUA) $$$ -             "useTime"      = "9323"

		--  *           @r|rank|int|排行
--  *           @r|leaderName|int|盟主名
--  *           @r|icon|UtfString|icon
--  *           @r|abbr|UtfString|联盟简称
--  *           @r|allianceName|UtfString|联盟名称
--  *           @r|useTime|long|用时

end




--tabview_cell
return AllianceBossRankView_DownCell
