--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local AllianceTransportCtl = class('AllianceTransportCtl')


local instance

AllianceTransportCtl.ATEventKey = {
	CollectInfo = "allianceCollect.info", 
	addLine = "allianceCollect.addLine",
	BuildInfo = "allianceCollect.buildInfo",
	delLine = "allianceCollect.delLine",
}
function AllianceTransportCtl.getInstance()
    if not instance then 
        instance = AllianceTransportCtl.new() 
    end
    return instance
end

function AllianceTransportCtl:ctor() -- 这里需要读取表
 
end



function AllianceTransportCtl:openTransporView(cityid,cityInfo)
	local view = Drequire("game.AlliancePlayMethod.territoryView.AllianceTransportView"):create(cityid,cityInfo)
  --  PopupViewController:addPopupInView(view)
    PopupViewController:addPopupView(view)
	
end 
function AllianceTransportCtl:openBuildView(params)
	local view = Drequire("game.AlliancePlayMethod.territoryView.AllianceVillageInfoView"):create(params)
  --  PopupViewController:addPopupInView(view)
    PopupViewController:addPopupView(view)
	
end 


---------------cmd-------------------------

function AllianceTransportCtl:requestAllianceCollectInfo(cityId) -- 全部建筑信息

    local  errorCallBack =  function(tbl) 
         gNotifierCenter:trigger("msgErrorCallBack",tbl)         
    end 
	utils.requestServer('allianceCollect.info', {{"pointId",CCInteger:create(cityId)}}, nil, function ( tbl )
	   gNotifierCenter:trigger(self.ATEventKey.CollectInfo,tbl)
    end ,nil,nil,errorCallBack)
end

function AllianceTransportCtl:requestAllianceCollectAdd(resCityId,buildCityId) -- 链接资源协议
	utils.requestServer('allianceCollect.add', 
    {{"pointId",CCInteger:create(resCityId)},{"territoryPointId",CCInteger:create(buildCityId)}}, nil, function ( tbl )
       dump(tbl,"allianceCollect.add")
    end ,nil)
end

function AllianceTransportCtl:requestAllianceCollectCancel(resCityId) --取消连线
	utils.requestServer('allianceCollect.cancel', 
    {{"pointId",CCInteger:create(resCityId)}}, nil, function ( tbl )
		gNotifierCenter:trigger(self.ATEventKey.delLine,tbl)
    end ,nil)
end

function AllianceTransportCtl:requestAllianceBuildInfo(resCityId) -- 建筑协议
	utils.requestServer('allianceCollect.buildingInfo', 
    {{"pointId",CCInteger:create(resCityId)}}, nil, function ( tbl )
       dump(tbl,"allianceCollect.buildingInfo")
	   gNotifierCenter:trigger(self.ATEventKey.BuildInfo,tbl)
    end ,nil)
end

return AllianceTransportCtl