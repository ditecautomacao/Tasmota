# Variáveis globais para acumulação offline
var offline_acc1 = 0
var offline_acc2 = 0
var offline_acc3 = 0
var offline_acc4 = 0
var offline_acc5 = 0
var offline_acc6 = 0
var offline_acc7 = 0
var offline_acc8 = 0
var s1_old = 0
var s2_old = 0
var s3_old = 0
var s4_old = 0
var connection_failed = false

# Função para atualizar os acumuladores
def update_accumulators()
    # 0. Ler o estado dos POWERs
    var power = tasmota.get_power()
    var s1 = sensors["Switch1"]
    var s2 = sensors["Switch2"]
    var s3 = sensors["Switch3"]
    var s4 = sensors["Switch4"]
    if power[0] || power[1] || power[2] || power[3] || (s1 == "OFF") || (s2 == "OFF") || (s3 == "OFF")|| (s4 == "OFF")
        # 1. Tentar ler os valores acumulados atuais do canal de leitura
        var client = webclient()
        var url_read = "https://api.thingspeak.com/channels/3380457/feeds.json?api_key=JBNMTQ7SNRQAL1YR&results=1"
        var response = nil
        var s = ""
        
        try
            response = client.begin(url_read)
            var r = client.GET()
            s = client.get_string()
        except .. as e
            print("Exception ao tentar conexão: " + str(e))
            response = nil
        end
        
        if response == nil
            # Se falhar a conexão, acumular localmente
            print("Erro ao conectar. Acumulando localmente...")
            connection_failed = true
            
            if power[0] offline_acc1 += 1 end
            if power[1] offline_acc2 += 1 end
            if power[2] offline_acc3 += 1 end
            if power[3] offline_acc4 += 1 end
            if s1 == "OFF" and s1_old != "ON"
    		acc5 += 1
	    end
            s1_old = s1
            if s2 == "OFF" and s2_old != "OFF"
    		acc6 += 1
	    end
            s2_old = s2            
	    if s3 == "OFF" and s3_old != "OFF"
    		acc7 += 1
	    end
            s3_old = s3
            if s4 == "OFF" and s4_old != "OFF"
    		acc8 += 1
	    end
            s4_old = s4
            return
        end        
        # Se chegou aqui, a conexão foi bem sucedida
        var feed = json.load(s)
        var acc1 = int(feed["feeds"][0]["field1"])
        var acc2 = int(feed["feeds"][0]["field2"])
        var acc3 = int(feed["feeds"][0]["field3"])
        var acc4 = int(feed["feeds"][0]["field4"])
        var acc5 = int(feed["feeds"][0]["field5"])
	var acc6 = int(feed["feeds"][0]["field6"])
	var acc7 = int(feed["feeds"][0]["field7"])
	var acc8 = int(feed["feeds"][0]["field8"])   
        # Se houve falha anterior e temos valores acumulados localmente
        if connection_failed && (offline_acc1 > 0 || offline_acc2 > 0 || offline_acc3 > 0 || offline_acc4 > 0 || offline_acc5 > 0 || offline_acc6 > 0 || offline_acc7 > 0 || offline_acc8 > 0)
            print("Conexão restabelecida. Enviando dados acumulados...")
            acc1 += offline_acc1
            acc2 += offline_acc2
            acc3 += offline_acc3
            acc4 += offline_acc4
            acc5 += offline_acc5
            acc6 += offline_acc6
            acc7 += offline_acc7
            acc8 += offline_acc8
            
            # Resetar acumuladores locais
            offline_acc1 = 0
            offline_acc2 = 0
            offline_acc3 = 0
            offline_acc4 = 0
            offline_acc5 = 0
            offline_acc6 = 0
            offline_acc7 = 0
            offline_acc8 = 0
            connection_failed = false
        end
        
        # Incrementar com os valores atuais
        if power[0] acc1 += 1 end
        if power[1] acc2 += 1 end
        if power[2] acc3 += 1 end
        if power[3] acc4 += 1 end
        if s1 == "OFF" and s1_old != "ON"
    		acc5 += 1
	end
        s1_old = s1
        if s2 == "OFF" and s2_old != "OFF"
    		acc6 += 1
	end
        s2_old = s2            
	if s3 == "OFF" and s3_old != "OFF"
    		acc7 += 1
        end
        s3_old = s3
        if s4 == "OFF" and s4_old != "OFF"
    		acc8 += 1
        end
        s4_old = s4
        
        # 3. Atualizar os acumuladores no canal de update
        var url_update = "https://api.thingspeak.com/update?api_key=L09KN8SVGRTX33UC" +
                         "&field1=" + str(acc1) +
                         "&field2=" + str(acc2) +
                         "&field3=" + str(acc3) +
                         "&field4=" + str(acc4) +
			 "&field5=" + str(acc5) +
			 "&field6=" + str(acc6) +
		 	 "&field7=" + str(acc7) +
                         "&field8=" + str(acc8)      
        try
            print(url_update)
            response = client.begin(url_update)
            var r = client.GET()
            var s_update = client.get_string()
            
            if response != nil
                print("Acc atual.: " + s_update)
            else
                print("Erro ao atualizar os acumuladores.")
                # Se falhar no envio, manter os valores acumulados
                connection_failed = true
                if power[0] offline_acc1 += 1 end
                if power[1] offline_acc2 += 1 end
                if power[2] offline_acc3 += 1 end
                if power[3] offline_acc4 += 1 end
                if s1 == "OFF" and s1_old != "ON"
    			offline_acc5 += 1
		    end
       	        s1_old = s1
                if s2 == "OFF" and s2_old != "OFF"
    			offline_acc6 += 1
	        end
                s2_old = s2            
	        if s3 == "OFF" and s3_old != "OFF"
	    		offline_acc7 += 1
	        end
                s3_old = s3
                if s4 == "OFF" and s4_old != "OFF"
    			offline_acc8 += 1
	        end
                s4_old = s4
            end
        except .. as e
            print("Exception ao tentar atualizar: " + str(e))
            connection_failed = true
            if power[0] offline_acc1 += 1 end
            if power[1] offline_acc2 += 1 end
            if power[2] offline_acc3 += 1 end
            if power[3] offline_acc4 += 1 end
            if s1 == "OFF" and s1_old != "ON"
    			offline_acc5 += 1
	    end
       	    s1_old = s1
            if s2 == "OFF" and s2_old != "OFF"
    			offline_acc6 += 1
	    end
            s2_old = s2            
	    if s3 == "OFF" and s3_old != "OFF"
	    		offline_acc7 += 1
	    end
            s3_old = s3
            if s4 == "OFF" and s4_old != "OFF"
    			offline_acc8 += 1
	    end
            s4_old = s4
        end
    end
end
tasmota.add_cron("0 */1 * * * *", /-> update_accumulators()) 
