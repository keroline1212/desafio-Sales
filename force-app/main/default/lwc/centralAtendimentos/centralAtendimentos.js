import { LightningElement, wire } from 'lwc';
import  buscarAtendimentos from '@salesforce/apex/CaseController.buscarAtendimentos';

export default class CentralAtendimentos extends LightningElement {

    @wire(buscarAtendimentos)
    atendimentos;

    colunas = [
        {
            label: 'Número',
            fieldName: 'CaseNumber',
     
        },

        {
            label: 'Assunto',
            fieldName: 'Subject',
        }
    ]

    termoPesquisa = '';

    handlePesquisa(event) {
        
        this.termoPesquisa = event.target.value

    }
    
    get atendimentosFiltrados() {
        const lista = this.atendimentos.data || [];

        return lista.filter((item) => {

            const assuntoCorresponde = item.Subject &&
                item.Subject.toLowerCase().includes(this.termoPesquisa.toLowerCase());

            const statusCorresponde = !this.statusSelecionado ||
                item.Status === this.statusSelecionado;

            return assuntoCorresponde && statusCorresponde;
        });
    }

    opcoesStatus = [
        {
            label: 'Opções de Status',
            value: ''
        },

        {
            label: 'Novo',
            value: 'New'
        },

        {
            label: 'Em andamento',
            value:  'Working'
        },

        {
            label: 'Concluído',
            value: 'Closed'
        }

    ];

    statusSelecionado = '';

    handleStatus(event)  {
        this.statusSelecionado = event.target.value;
    }

}